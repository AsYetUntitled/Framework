#include "\life_server\script_macros.hpp"
/*
    File: fn_asyncCall.sqf
    Author: Bryan "Tonic" Boardwine
    Updated for extDB4 (Native Intercept API)

    Description:
    Commits an asynchronous call to extDB4 using native SQF types
    (no 10 KB multipart limit, no call compile, supports prepared statements).

    Parameters:
        0: STRING (Query to be ran).
        1: INTEGER (1 = ASYNC fire-and-forget for update/insert, 2 = ASYNC + return for queries).
        2: BOOL (False to return the first row, true to return all rows as an array of arrays).
        3: ARRAY or HASHMAP (Optional prepared statement parameters for ? or :named placeholders).
*/
params [
    ["_queryStmt", "", [""]],
    ["_mode", 1, [0]],
    ["_multiarr", false, [false]],
    ["_params", [], [[], createHashMap]]
];

if (_queryStmt isEqualTo "") exitWith {
    if (_mode isEqualTo 1) then {false} else {[]};
};

private _proto = EXTDB_PROTO;
private _hasParams = count _params > 0;

if (_mode isEqualTo 1) exitWith {
    if (_hasParams) then {
        _proto dbExecute [_queryStmt, _params];
    } else {
        _proto dbExecute _queryStmt;
    };
};

private _queryResult = if (canSuspend) then {
    private _ticket = if (_hasParams) then {
        _proto dbAsyncQuery [_queryStmt, _params];
    } else {
        _proto dbAsyncQuery _queryStmt;
    };
    if (_ticket isEqualTo "") exitWith {
        [false, "Failed to queue async query"];
    };
    waitUntil {dbIsReady _ticket};
    dbFetch _ticket;
} else {
    if (_hasParams) then {
        _proto dbQuery [_queryStmt, _params];
    } else {
        _proto dbQuery _queryStmt;
    };
};

if !(_queryResult param [0, false]) exitWith {
    diag_log format ["extDB4: Protocol Error: %1 | Query: %2", _queryResult param [1, "Unknown error"], _queryStmt];
    [];
};

private _return = _queryResult param [1, []];
if (!_multiarr && {count _return > 0}) then {
    _return = _return select 0;
};

_return;
