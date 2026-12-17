#include "..\..\script_macros.hpp"
/*
    File: fn_accType.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Checks what weapon slot a given attachment is compatible with using native compatibleItems.

    Returns:
    0: Not compatible / Error
    1: Primary
    2: Secondary
    3: Handgun
*/
params [
    ["_item","",[""]],
    ["_type",0,[0]]
];

if (_item isEqualTo "" || {_type isEqualTo 0}) exitWith {0};

private _itemLower = toLower _item;
private _ret = 0;

{
    if !(_x isEqualTo "") then {
        private _compat = (compatibleItems _x) apply {toLower _x};
        if (_itemLower in _compat) exitWith {
            _ret = _forEachIndex + 1;
        };
    };
} forEach [primaryWeapon player, secondaryWeapon player, handgunWeapon player];

_ret;
