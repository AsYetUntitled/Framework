/*
    File: fn_mresString.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Sanitizes a string by stripping characters unsafe for legacy unparameterized SQL.
*/
private _string = param [0, "", [""]];
private _filter = toArray "'/\`:|;,{}-""<>";

_string = (toArray _string) select {!(_x in _filter)};

toString _string;
