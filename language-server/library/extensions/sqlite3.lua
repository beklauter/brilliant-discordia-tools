---@meta sqlite3

---@class sqlite3
local sqlite3 = {}

--- Opens a database file. `":memory:"` opens a temporary database in memory.
---@param path string The path of the file
---@param mode? "ro"|"rw"|"rwc" Read only, read and write, or read, write and create the file (default)
---@return sqlite3.Connection
function sqlite3.open(path, mode) end

--- Marks a string as a BLOB, so it is stored as binary data.
---@param str string
---@return sqlite3.Blob
function sqlite3.blob(str) end

--- Binary data, made with `sqlite3.blob`.
---@class sqlite3.Blob

--- The result of `Connection:exec`, sorted by columns: `t[1]` or `t.name` is a list with all values of this column,
--- `t[column][row]` is a single value. `t[0]` has the names of the columns.
---@alias sqlite3.ResultSet table<string|integer, any[]>

--- A value in the database.
---@alias sqlite3.Value nil|number|string|boolean|ffi.cdata*|sqlite3.Blob

--- An open database. You can also call it to print a result: `conn "SELECT * FROM t"`.
---@class sqlite3.Connection
---@overload fun(commands: string, out?: function)
local Connection = {}

--- Closes the database and all open statements.
function Connection:close() end

--- Prepares a command with `?` as placeholders. Always use this for text from users, it protects you from SQL injection.
--- ```lua
--- local stmt = conn:prepare("INSERT INTO users VALUES(?, ?)")
--- stmt:reset():bind(user.id, user.name):step()
--- ```
---@param sql string
---@return sqlite3.Statement
function Connection:prepare(sql) end

--- Runs one or more SQL commands, separated by `;`.
--- Returns only the result of the last command, sorted by columns.
---@param commands string
---@param get? "h"|"k"|"i"|"hk"|"hi"|"ik"|"hik" `h` adds the column names in `[0]`, `k` lets you use names, `i` lets you use numbers. Default: `"hik"`
---@return sqlite3.ResultSet|nil result
---@return integer nrows The number of rows
function Connection:exec(commands, get) end

--- Runs a command that gives exactly one row and returns its values.
--- ```lua
--- local id, num = conn:rowexec("SELECT id, num FROM t WHERE id = 'x'")
--- ```
---@param command string
---@return sqlite3.Value ...
function Connection:rowexec(command) end

--- Adds your own SQL function, written in Lua. `nil` removes it.
---@param name string
---@param f? fun(...: sqlite3.Value): sqlite3.Value
function Connection:setscalar(name, f) end

--- Adds your own aggregate function, like SUM or COUNT, written in Lua.
---@param name string
---@param initstate? fun(): any
---@param step? fun(state: any, ...: sqlite3.Value)
---@param final? fun(state: any): sqlite3.Value
function Connection:setaggregate(name, initstate, step, final) end

--- A prepared command, made with `Connection:prepare`.
---@class sqlite3.Statement
local Statement = {}

--- Resets the statement, so you can run it again.
---@return sqlite3.Statement
function Statement:reset() end

--- Closes the statement.
function Statement:close() end

--- Runs the statement one step further.
--- Returns the current row as a list, or `nil` if there are no more rows.
---@param row? table This table is filled instead of a new one
---@param header? table This table is filled with the column names
---@return sqlite3.Value[]|nil
function Statement:step(row, header) end

--- Returns all remaining results sorted by columns, like `Connection:exec`.
---@param get? string
---@param maxrecords? integer
---@return sqlite3.ResultSet|nil result
---@return integer nrows
function Statement:resultset(get, maxrecords) end

--- Fills all `?` at once: `stmt:reset():bind("id", 200):step()`
---@param ... sqlite3.Value
---@return sqlite3.Statement
function Statement:bind(...) end

--- Fills a single `?`. The first one is `1`.
---@param i integer
---@param v sqlite3.Value
---@return sqlite3.Statement
function Statement:bind1(i, v) end

--- Removes all filled values.
---@return sqlite3.Statement
function Statement:clearbind() end

return sqlite3
