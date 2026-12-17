/*
    File: fn_mresToArray.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Decodes an Altis Life mres-encoded array string back into an SQF array.
    Handles both single-quoted and double-quoted TEXT/VARCHAR storage from extDB4.
*/
private _array = param [0, "", ["", []]];
if (_array isEqualType []) exitWith {_array};
if (_array isEqualTo "") exitWith {[]};
_array = toArray _array;

for "_i" from 0 to (count _array) - 1 do {
    if ((_array select _i) isEqualTo 96) then {
        _array set [_i, 39];
    };
};

_array = toString _array;
_array = call compile format ["%1", _array];
if (_array isEqualType "") then {
    _array = call compile format ["%1", _array];
};
if (isNil "_array" || {!(_array isEqualType [])}) exitWith {[]};
_array;
