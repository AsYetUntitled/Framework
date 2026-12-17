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

private _callerUID = RPC_CALLER_UID;
if (!(_callerUID isEqualTo "SERVER") && {!(_callerUID isEqualTo _uid)}) exitWith {
    diag_log format ["[SECURITY] Rejected TON_fnc_addHouse UID spoof: caller=%1 target=%2",_callerUID,_uid];
};

_housePos = str (getPosATL _house);

_query = "INSERT INTO houses (pid, pos, owned) VALUES(?, ?, 1)";
if (EXTDB_SETTING(getNumber,"DebugMode") isEqualTo 1) then {
    diag_log format ["Query: %1 | Params: %2",_query,[_uid,_housePos]];
};

EXTDB_PROTO dbAsync [_query,[_uid,_housePos],{
    params ["_ok","","_meta","_houseObj"];
    if (_ok && {!isNull _houseObj}) then {
        private _hid = _meta getOrDefault ["insertIdNum",-1];
        if (_hid isEqualType 0 && {_hid > 0}) then {
            _houseObj setVariable ["house_id",_hid,true];
        };
    };
},_house];
