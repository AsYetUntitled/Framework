#include "..\..\script_macros.hpp"
/*
    File: fn_saveGear.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Saves the player's full Arma 3 unit loadout (preserving backpack weapon attachments
    and exact magazine ammo counts) plus configured virtual items.
*/
private _loadout = getUnitLoadout player;

if (!(playerSide isEqualTo west) && {!(playerSide isEqualTo civilian && {LIFE_SETTINGS(getNumber,"save_civilian_weapons") isEqualTo 1})}) then {
    _loadout set [0, []];
    _loadout set [1, []];
    _loadout set [2, []];
};

private _yItems = [];
if (LIFE_SETTINGS(getNumber,"save_virtualItems") isEqualTo 1) then {
    {
        private _val = ITEM_VALUE(_x);
        if (_val > 0) then {
            _yItems pushBack [_x,_val];
        };
    } forEach (LIFE_SETTINGS(getArray,"saved_virtualItems"));
};

life_gear = ["LOADOUT_V2",_loadout,_yItems];
