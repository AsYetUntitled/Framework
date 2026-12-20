#include "..\..\script_macros.hpp"
/*
    File: fn_onTakeItem.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Blocks the unit from taking something they should not have.
*/
params [
    ["_unit",objNull,[objNull]],
    ["_container",objNull,[objNull]],
    ["_item","",[""]]
];

if (isNull _unit || {_item isEqualTo ""}) exitWith {};
private _restrictedClothing = LIFE_SETTINGS(getArray,"restricted_uniforms");
private _restrictedWeapons = LIFE_SETTINGS(getArray,"restricted_weapons");

switch (playerSide) do {
    case west: {
        if (_item in ["U_Rangemaster"]) then {
            [] call life_fnc_playerSkins;
        };
    };
    case civilian: {
        if (LIFE_SETTINGS(getNumber,"restrict_clothingPickup") isEqualTo 1) then {
            if (_item in _restrictedClothing) then {
                [_item,false,false,false,false] call life_fnc_handleItem;
            };
        };
        if (LIFE_SETTINGS(getNumber,"restrict_weaponPickup") isEqualTo 1) then {
            if (_item in _restrictedWeapons) then {
                [_item,false,false,false,false] call life_fnc_handleItem;
            };
        };
        if (_item in ["U_C_Poloshirt_blue","U_C_Poloshirt_burgundy","U_C_Poloshirt_stripped","U_C_Poloshirt_tricolour","U_C_Poloshirt_salmon","U_C_Poloshirt_redwhite","U_C_Commoner1_1"]) then {
            [] call life_fnc_playerSkins;
        };
    };
    case independent: {
        if (_item in ["U_Rangemaster"]) then {
            [] call life_fnc_playerSkins;
        };
        if (LIFE_SETTINGS(getNumber,"restrict_medic_weapons") isEqualTo 1) then {
            // Only restrict actual firearms (1=Primary, 2=Handgun, 4=Launcher), not FirstAidKit/Medikit/items in CfgWeapons
            if (isClass (configFile >> "CfgWeapons" >> _item) && {getNumber (configFile >> "CfgWeapons" >> _item >> "type") in [1,2,4]}) then {
                [_item,false,false,false,false] call life_fnc_handleItem;
                _unit removeWeapon _item;
            };
        };
    };
};
