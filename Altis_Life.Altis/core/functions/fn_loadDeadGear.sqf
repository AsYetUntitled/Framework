#include "..\..\script_macros.hpp"
/*
    File: fn_loadDeadGear.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Restores a player's full Arma 3 unit loadout upon revival (with attachments & ammo intact).
*/
private _loadout = param [0,[],[[]]];
if (_loadout isEqualTo []) exitWith {};

if (isSwitchingWeapon player) then {
    waitUntil {!isSwitchingWeapon player};
};

player setUnitLoadout _loadout;
life_maxWeight = if (backpack player isEqualTo "") then {
    LIFE_SETTINGS(getNumber,"total_maxWeight");
} else {
    LIFE_SETTINGS(getNumber,"total_maxWeight") + round (FETCH_CONFIG2(getNumber,"CfgVehicles",(backpack player),"maximumload") / 4);
};
[] call life_fnc_playerSkins;
