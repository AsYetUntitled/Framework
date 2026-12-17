#include "..\..\script_macros.hpp"
/*
    File: fn_openInventory.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Starts the initialization of vehicle virtual inventory menu.
*/
if (dialog || {life_action_inUse}) exitWith {};
private _vehicle = param [0,objNull,[objNull]];
if (isNull _vehicle || {!alive _vehicle} || {!(_vehicle isKindOf "Car" || {_vehicle isKindOf "Air"} || {_vehicle isKindOf "Ship"} || {_vehicle isKindOf "Box_IND_Grenades_F"} || {_vehicle isKindOf "B_supplyCrate_F"})}) exitWith {};
if (player distance _vehicle > 10) exitWith {};
if (_vehicle getVariable ["trunk_in_use",false]) exitWith {hint localize "STR_MISC_VehInvUse";};

_vehicle setVariable ["trunk_in_use",true,true];
_vehicle setVariable ["trunk_in_use_by",player,true];

if (!createDialog "TrunkMenu") exitWith {
    _vehicle setVariable ["trunk_in_use",false,true];
    _vehicle setVariable ["trunk_in_use_by",objNull,true];
    hint localize "STR_MISC_DialogError";
};
disableSerialization;

if (_vehicle isKindOf "Box_IND_Grenades_F" || {_vehicle isKindOf "B_supplyCrate_F"}) then {
    ctrlSetText [3501,format [(localize "STR_MISC_HouseStorage") + " - %1",getText (configFile >> "CfgVehicles" >> (typeOf _vehicle) >> "displayName")]];
} else {
    ctrlSetText [3501,format [(localize "STR_MISC_VehStorage") + " - %1",getText (configFile >> "CfgVehicles" >> (typeOf _vehicle) >> "displayName")]];
};

private _veh_data = [_vehicle] call life_fnc_vehicleWeight;
if ((_veh_data select 0) isEqualTo -1) exitWith {
    closeDialog 0;
    _vehicle setVariable ["trunk_in_use",false,true];
    _vehicle setVariable ["trunk_in_use_by",objNull,true];
    hint localize "STR_MISC_NoStorageVeh";
};

ctrlSetText [3504,format [(localize "STR_MISC_Weight") + " %1/%2",_veh_data select 1,_veh_data select 0]];
[_vehicle] call life_fnc_vehInventory;
life_trunk_vehicle = _vehicle;

_vehicle spawn {
    waitUntil {
        sleep 0.1;
        isNull (findDisplay 3500) || {!alive player} || {isNull _this} || {!alive _this} || {player distance _this > 10} || {!((_this getVariable ["trunk_in_use_by",objNull]) isEqualTo player)}
    };

    if (!isNull (findDisplay 3500)) then {
        closeDialog 0;
    };

    if (!isNull _this && {(_this getVariable ["trunk_in_use_by",objNull]) isEqualTo player}) then {
        _this setVariable ["trunk_in_use",false,true];
        _this setVariable ["trunk_in_use_by",objNull,true];
    };

    if (isNull _this) exitWith {};

    if (_this isKindOf "Box_IND_Grenades_F" || {_this isKindOf "B_supplyCrate_F"}) then {
        if (life_HC_isActive) then {
            [_this] remoteExecCall ["HC_fnc_updateHouseTrunk",HC_Life];
        } else {
            [_this] remoteExecCall ["TON_fnc_updateHouseTrunk",RSERV];
        };
    } else {
        if (LIFE_SETTINGS(getNumber,"save_vehicle_virtualItems") isEqualTo 1 && {(_this isKindOf "Car") || {_this isKindOf "Air"} || {_this isKindOf "Ship"}}) then {
            [] call SOCK_fnc_updateRequest;
            if (life_HC_isActive) then {
                [_this,2] remoteExecCall ["HC_fnc_vehicleUpdate",HC_Life];
            } else {
                [_this,2] remoteExecCall ["TON_fnc_vehicleUpdate",RSERV];
            };
        };
    };
};
