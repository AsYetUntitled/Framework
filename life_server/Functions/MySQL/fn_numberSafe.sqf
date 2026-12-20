/*
    File: fn_numberSafe.sqf
    Author: Karel Moricky

    Description:
    Convert a number into string (avoiding scientific notation).
    Preserves 64-bit precision strings returned directly by extDB4.

    Parameter(s):
    _this: NUMBER or STRING

    Returns:
    STRING
*/
private _raw = param [0, 0, [0, ""]];
if (_raw isEqualType "") exitWith {_raw};

private _mod = param [1, 3, [0]];
private _digits = _raw call BIS_fnc_numberDigits;
private _digitsCount = count _digits - 1;
private _modBase = _digitsCount % _mod;
private _numberText = "";
{
    _numberText = _numberText + str _x;
    if ((_forEachIndex - _modBase) % _mod isEqualTo 0 && {!(_forEachIndex isEqualTo _digitsCount)}) then {
        _numberText = _numberText + "";
    };
} forEach _digits;
_numberText;
