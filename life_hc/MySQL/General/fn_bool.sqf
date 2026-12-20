/*
    File: fn_bool.sqf
    Author: TAW_Tonic

    Description:
    Handles bool conversion for MySQL/MariaDB (0 = false, 1 = true).
*/
private _bool = param [0, 0, [false, 0]];
private _mode = param [1, 0, [0]];

switch (_mode) do {
    case 0: {
        if (_bool isEqualType 0) exitWith {_bool};
        if (_bool) then {1} else {0};
    };

    case 1: {
        if (_bool isEqualType true) exitWith {_bool};
        if !(_bool isEqualType 0) exitWith {false};
        switch (_bool) do {
            case 0: {false};
            case 1: {true};
            default {false};
        };
    };
};
