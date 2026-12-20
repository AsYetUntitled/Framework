#include "..\..\script_macros.hpp"
/*
    File: fn_loadGear.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Loads saved player gear. Supports native LOADOUT_V2 (getUnitLoadout/setUnitLoadout)
    and seamlessly falls back to legacy 17-element gear arrays from older databases.
*/
private _itemArray = life_gear;
waitUntil {!(isNull (findDisplay 46))};
if (isSwitchingWeapon player) then {
    waitUntil {!isSwitchingWeapon player};
};

if (_itemArray isEqualTo []) exitWith {
    [] call life_fnc_stripDownPlayer;
    [] call life_fnc_startLoadout;
};

if ((_itemArray param [0,""]) isEqualTo "LOADOUT_V2") exitWith {
    private _loadout = _itemArray param [1,[],[[]]];
    private _yItems = _itemArray param [2,[],[[]]];

    if (_loadout isEqualTo []) exitWith {
        [] call life_fnc_stripDownPlayer;
        [] call life_fnc_startLoadout;
    };

    player setUnitLoadout _loadout;

    life_maxWeight = if (backpack player isEqualTo "") then {
        LIFE_SETTINGS(getNumber,"total_maxWeight");
    } else {
        LIFE_SETTINGS(getNumber,"total_maxWeight") + round (FETCH_CONFIG2(getNumber,"CfgVehicles",(backpack player),"maximumload") / 4);
    };

    {
        [true,(_x select 0),(_x select 1)] call life_fnc_handleInv;
    } forEach _yItems;

    [] call life_fnc_playerSkins;
};

// Legacy 17-element array fallback for existing Altis Life databases
[] call life_fnc_stripDownPlayer;

_itemArray params [
    ["_uniform",""],
    ["_vest",""],
    ["_backpack",""],
    ["_goggles",""],
    ["_headgear",""],
    ["_items",[]],
    ["_prim",""],
    ["_seco",""],
    ["_uItems",[]],
    ["_uMags",[]],
    ["_bItems",[]],
    ["_bMags",[]],
    ["_vItems",[]],
    ["_vMags",[]],
    ["_pItems",[]],
    ["_hItems",[]],
    ["_yItems",[]]
];

private "_handle";
if (!(_goggles isEqualTo "")) then {_handle = [_goggles,true,false,false,false] spawn life_fnc_handleItem; waitUntil {scriptDone _handle};};
if (!(_headgear isEqualTo "")) then {_handle = [_headgear,true,false,false,false] spawn life_fnc_handleItem; waitUntil {scriptDone _handle};};
if (!(_uniform isEqualTo "")) then {_handle = [_uniform,true,false,false,false] spawn life_fnc_handleItem; waitUntil {scriptDone _handle};};
if (!(_vest isEqualTo "")) then {_handle = [_vest,true,false,false,false] spawn life_fnc_handleItem; waitUntil {scriptDone _handle};};
if (!(_backpack isEqualTo "")) then {_handle = [_backpack,true,false,false,false] spawn life_fnc_handleItem; waitUntil {scriptDone _handle};};

{_handle = [_x,true,false,false,false] spawn life_fnc_handleItem; waitUntil {scriptDone _handle};} forEach _items;

{player addItemToUniform _x;} forEach _uItems;
{(uniformContainer player) addItemCargoGlobal [_x,1];} forEach _uMags;
{player addItemToVest _x;} forEach _vItems;
{(vestContainer player) addItemCargoGlobal [_x,1];} forEach _vMags;
{player addItemToBackpack _x;} forEach _bItems;
{(backpackContainer player) addItemCargoGlobal [_x,1];} forEach _bMags;

life_maxWeight = if (backpack player isEqualTo "") then {LIFE_SETTINGS(getNumber,"total_maxWeight")} else {LIFE_SETTINGS(getNumber,"total_maxWeight") + round(FETCH_CONFIG2(getNumber,"CfgVehicles",(backpack player),"maximumload") / 4)};
{
    [true,(_x select 0),(_x select 1)] call life_fnc_handleInv;
} forEach _yItems;

if (!(_prim isEqualTo "")) then {_handle = [_prim,true,false,false,false] spawn life_fnc_handleItem; waitUntil {scriptDone _handle};};
if (!(_seco isEqualTo "")) then {_handle = [_seco,true,false,false,false] spawn life_fnc_handleItem; waitUntil {scriptDone _handle};};

{
    if (!(_x isEqualTo "")) then {
        player addPrimaryWeaponItem _x;
    };
} forEach _pItems;
{
    if (!(_x isEqualTo "")) then {
        player addHandgunItem _x;
    };
} forEach _hItems;

[] call life_fnc_playerSkins;
