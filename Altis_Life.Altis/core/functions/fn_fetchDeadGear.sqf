#include "..\..\script_macros.hpp"
/*
    File: fn_fetchDeadGear.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Captures a player's full Arma 3 unit loadout on death (preserving weapon attachments
    and exact magazine ammo counts) while respecting drop_weapons_onDeath.
*/
params [["_unit",objNull,[objNull]]];
if (isNull _unit) exitWith {[]};

private _loadout = getUnitLoadout _unit;
if (LIFE_SETTINGS(getNumber,"drop_weapons_onDeath") isEqualTo 1) then {
    _loadout set [0, []];
    _loadout set [1, []];
    _loadout set [2, []];
};

_loadout;
