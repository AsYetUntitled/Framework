#include "\life_hc\hc_macros.hpp"
/*
    File: fn_addHouse.sqf
    Author: Bryan "Tonic" Boardwine

    This file is for Nanou's HeadlessClient.

    Description:
    Blah
*/
private ["_housePos","_query"];
params [
    ["_uid","",[""]],
    ["_house",objNull,[objNull]]
];
if (isNull _house || _uid isEqualTo "") exitWith {};

_housePos = str (getPosATL _house);

_query = "INSERT INTO houses (pid, pos, owned) VALUES(?, ?, 1)";
[_query,1,false,[_uid,_housePos]] call HC_fnc_asyncCall;

sleep 0.3;

_query = "SELECT id FROM houses WHERE pos=? AND pid=? AND owned=1";
_queryResult = [_query,2,false,[_housePos,_uid]] call HC_fnc_asyncCall;

_house setVariable ["house_id",(_queryResult select 0),true];
