#include "\life_server\script_macros.hpp"
/*
    File: fn_addHouse.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Inserts the players newly bought house in the database.
*/
private ["_housePos","_query"];
params [
    ["_uid","",[""]],
    ["_house",objNull,[objNull]]
];
if (isNull _house || _uid isEqualTo "") exitWith {};

_housePos = str (getPosATL _house);

_query = "INSERT INTO houses (pid, pos, owned) VALUES(?, ?, 1)";
if (EXTDB_SETTING(getNumber,"DebugMode") isEqualTo 1) then {
    diag_log format ["Query: %1 | Params: %2",_query,[_uid,_housePos]];
};

[_query,1,false,[_uid,_housePos]] call DB_fnc_asyncCall;

uiSleep 0.3;

_query = "SELECT id FROM houses WHERE pos=? AND pid=? AND owned=1";
_queryResult = [_query,2,false,[_housePos,_uid]] call DB_fnc_asyncCall;
//systemChat format ["House ID assigned: %1",_queryResult select 0];
_house setVariable ["house_id",(_queryResult select 0),true];
