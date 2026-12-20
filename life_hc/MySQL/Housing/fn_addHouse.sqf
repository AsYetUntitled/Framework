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
EXTDB_PROTO dbAsync [_query,[_uid,_housePos],{
    params ["_ok","","_meta","_houseObj"];
    if (_ok && {!isNull _houseObj}) then {
        private _hid = _meta getOrDefault ["insertIdNum",-1];
        if (_hid isEqualType 0 && {_hid > 0}) then {
            _houseObj setVariable ["house_id",_hid,true];
        };
    };
},_house];
