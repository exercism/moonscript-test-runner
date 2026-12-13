-- A busted helper that captures what the student's code writes to stdout
-- (print, io.write, io.stdout:write) for each test, so that stdout stays
-- clean for busted's JSON report.
--
-- The captured output is written, as a JSON object mapping the full test name
-- to its output, to the file named by the CAPTURE_FILE environment variable.

local json = require 'dkjson'
local busted = require 'busted'

local capture_file = os.getenv 'CAPTURE_FILE'
if not capture_file then return end

local real_write = io.write
local real_stdout = io.stdout

local buffer = {}
local results = {}
local capturing = true

local function append(...)
  for i = 1, select('#', ...) do
    buffer[#buffer + 1] = tostring((select(i, ...)))
  end
end

-- the real stdout, used by busted itself to emit its report
local function restore()
  capturing = false
  io.write = real_write
  io.stdout = real_stdout
end

_G.print = function(...)
  local parts = table.pack(...)
  for i = 1, parts.n do parts[i] = tostring(parts[i]) end
  buffer[#buffer + 1] = table.concat(parts, '\t') .. '\n'
end

-- Note: busted's JSON handler keeps a reference to io.write from when it is
-- loaded, i.e. this function. Once capturing stops it must pass through.
io.write = function(...)
  if not capturing then return real_write(...) end
  append(...)
  return io.stdout
end

-- a stand-in for io.stdout that swallows writes
local proxy = {}
function proxy.write(self, ...) append(...); return self end
function proxy.flush(self) return self end
function proxy.close(self) return true end
function proxy.setvbuf(self) return true end
function proxy.lines() return function() end end
function proxy.read() return nil end
function proxy.seek() return 0 end
io.stdout = setmetatable(proxy, {
  __index = function(_, k) return real_stdout[k] end,
  __tostring = function() return 'file (stdout)' end,
})

-- Same logic as busted's output handler base, so names match the report.
local function full_name(context)
  local parent = busted.parent(context)
  local names = { (context.name or context.descriptor) }
  while parent and (parent.name or parent.descriptor)
        and parent.descriptor ~= 'file' do
    table.insert(names, 1, parent.name or parent.descriptor)
    parent = busted.parent(parent)
  end
  return table.concat(names, ' ')
end

busted.subscribe({ 'test', 'start' }, function()
  buffer = {}
end)

busted.subscribe({ 'test', 'end' }, function(element)
  if #buffer > 0 then
    results[full_name(element)] = table.concat(buffer)
  end
  buffer = {}
end)

busted.subscribe({ 'suite', 'end' }, function()
  restore()
  local fh = io.open(capture_file, 'w')
  if fh then
    fh:write(json.encode(results))
    fh:close()
  end
  return nil, true -- let busted's own subscribers run too
end, { priority = 1 })
