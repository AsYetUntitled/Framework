/*
    File: fn_mresToArray.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Safely decodes an Altis Life mres-encoded array string back into an SQF array
    using native parseSimpleArray (zero call compile / immune to SQF code injection).
*/
private _str = param [0, "", ["", []]];
if (_str isEqualType []) exitWith {_str};
if (_str isEqualTo "") exitWith {[]};

// Strip legacy outer double-quote wrapper stored by mresArray (""[...]"" -> [...])
private _len = count _str;
if (_len >= 2 && {(_str select [0, 1]) isEqualTo """"} && {(_str select [_len - 1, 1]) isEqualTo """"}) then {
    _str = _str select [1, _len - 2];
};

private _arr = toArray _str;
for "_i" from 0 to (count _arr) - 1 do {
    if ((_arr select _i) isEqualTo 96) then {
        _arr set [_i, 34];
    };
};

private _parsed = parseSimpleArray (toString _arr);
if (isNil "_parsed" || {!(_parsed isEqualType [])}) exitWith {[]};
_parsed;
