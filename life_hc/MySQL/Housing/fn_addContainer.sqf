#include "\life_hc\hc_macros.hpp"
/*
    File: fn_addContainer.sqf
    Author: NiiRoZz

    This file is for Nanou's HeadlessClient.

    Description:
    Add container in Database.
*/
private ["_containerPos","_query","_className","_dir"];
params [
    ["_uid","",[""]],
    ["_container",objNull,[objNull]]
];

if (isNull _container || _uid isEqualTo "") exitWith {};

_containerPos = str (getPosATL _container);
_className = typeOf _container;
_dir = str [vectorDir _container, vectorUp _container];

_query = "INSERT INTO containers (pid, pos, classname, inventory, gear, owned, dir) VALUES(?, ?, ?, '""[[],0]""', '""[]""', 1, ?)";
[_query,1,false,[_uid,_containerPos,_className,_dir]] call HC_fnc_asyncCall;

sleep 0.3;

_query = "SELECT id FROM containers WHERE pos=? AND pid=? AND owned=1";
_queryResult = [_query,2,false,[_containerPos,_uid]] call HC_fnc_asyncCall;

_container setVariable ["container_id",(_queryResult select 0),true];
