#include "\life_server\script_macros.hpp"
/*
    File: fn_addContainer.sqf
    Author: NiiRoZz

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
if (EXTDB_SETTING(getNumber,"DebugMode") isEqualTo 1) then {
    diag_log format ["Query: %1 | Params: %2",_query,[_uid,_containerPos,_className,_dir]];
};

[_query,1,false,[_uid,_containerPos,_className,_dir]] call DB_fnc_asyncCall;

uiSleep 0.3;

_query = "SELECT id FROM containers WHERE pos=? AND pid=? AND owned=1";
_queryResult = [_query,2,false,[_containerPos,_uid]] call DB_fnc_asyncCall;
//systemChat format ["House ID assigned: %1",_queryResult select 0];
_container setVariable ["container_id",(_queryResult select 0),true];
