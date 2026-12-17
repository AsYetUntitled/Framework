#include "\life_server\script_macros.hpp"
/*
    File: fn_houseGarage.sqf
    Author: BoGuu
    Description:
    Database functionality for house garages.
*/

params [
    ["_uid","",[""]],
    ["_house",objNull,[objNull]],
    ["_mode",-1,[0]]
];

if (_uid isEqualTo "") exitWith {};
if (isNull _house) exitWith {};
if (_mode isEqualTo -1) exitWith {};

private _callerUID = RPC_CALLER_UID;
private _houseOwner = (_house getVariable ["house_owner",[""]]) param [0,"",[""]];
if (!(_callerUID isEqualTo "SERVER") && {!(_callerUID isEqualTo _uid) || {!(_callerUID isEqualTo _houseOwner)}}) exitWith {
    diag_log format ["[SECURITY] Rejected TON_fnc_houseGarage unauthorized caller=%1 target=%2 owner=%3",_callerUID,_uid,_houseOwner];
};

private _housePos = str (getPosATL _house);
private "_query";

if (_mode isEqualTo 0) then {
    _query = "UPDATE houses SET garage=1 WHERE pid=? AND pos=?";
} else {
    _query = "UPDATE houses SET garage=0 WHERE pid=? AND pos=?";
};

if (EXTDB_SETTING(getNumber,"DebugMode") isEqualTo 1) then {
    diag_log format ["Query: %1 | Params: %2",_query,[_uid,_housePos]];
};

[_query,1,false,[_uid,_housePos]] call DB_fnc_asyncCall;