#include "\life_server\script_macros.hpp"
/*
    File: fn_chopShopSell.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Checks whether or not the vehicle is persistent or temp and sells it.
*/
params [
    ["_unit",objNull,[objNull]],
    ["_vehicle",objNull,[objNull]],
    ["_price",500,[0]]
];

//Error checks & server-side authorization
private _targetOwner = if (remoteExecutedOwner > 0) then {remoteExecutedOwner} else {owner _unit};
if (isNull _vehicle || {isNull _unit} || {!alive _vehicle} || {count crew _vehicle > 0}) exitWith {
    [] remoteExecCall ["life_fnc_chopShopSold",_targetOwner];
};

private _callerUID = RPC_CALLER_UID;
if (!(_callerUID isEqualTo "SERVER") && {!(owner _unit isEqualTo remoteExecutedOwner)}) exitWith {
    diag_log format ["[SECURITY] Rejected TON_fnc_chopShopSell unit spoof caller=%1",_callerUID];
};

if (_unit distance _vehicle > 50) exitWith {
    diag_log format ["[SECURITY] Rejected TON_fnc_chopShopSell distance exploit caller=%1 dist=%2",_callerUID,_unit distance _vehicle];
    [] remoteExecCall ["life_fnc_chopShopSold",_targetOwner];
};

private _chopable = LIFE_SETTINGS(getArray,"chopShop_vehicles");
if ((_chopable findIf {_vehicle isKindOf _x}) isEqualTo -1) exitWith {
    [] remoteExecCall ["life_fnc_chopShopSold",_targetOwner];
};

if (_vehicle getVariable ["chopped",false]) exitWith {
    [] remoteExecCall ["life_fnc_chopShopSold",_targetOwner];
};
_vehicle setVariable ["chopped",true];

//Compute authoritative chop price on server (never trust client-passed price)
private _vehClass = typeOf _vehicle;
private _cfgClass = if (isClass (missionConfigFile >> "LifeCfgVehicles" >> _vehClass)) then {_vehClass} else {"Default"};
_price = round ((M_CONFIG(getNumber,"LifeCfgVehicles",_cfgClass,"price")) * (LIFE_SETTINGS(getNumber,"vehicle_chopShop_multiplier")));
if (_price < 0) then {_price = 0;};

private _displayName = FETCH_CONFIG2(getText,"CfgVehicles",_vehClass,"displayName");

private _dbInfo = _vehicle getVariable ["dbInfo",[]];
if (count _dbInfo > 0) then {
    _dbInfo params ["_uid","_plate",["_vid",-1]];
    if !(_vid isEqualTo -1) then {
        ["UPDATE vehicles SET alive=0 WHERE id=? AND pid=?",1,false,[_vid,_uid]] call DB_fnc_asyncCall;
    } else {
        ["UPDATE vehicles SET alive=0 WHERE pid=? AND plate=?",1,false,[_uid,_plate]] call DB_fnc_asyncCall;
    };
};

deleteVehicle _vehicle;

[_price,_displayName] remoteExecCall ["life_fnc_chopShopSold",_targetOwner];