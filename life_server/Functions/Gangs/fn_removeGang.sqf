#include "\life_server\script_macros.hpp"
/*
    File: fn_removeGang.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Removes gang from database
*/
private ["_group","_groupID"];
_group = param [0,grpNull,[grpNull]];
if (isNull _group) exitWith {};

_groupID = _group getVariable ["gang_id",-1];
if (_groupID isEqualTo -1) exitWith {};

private _callerUID = RPC_CALLER_UID;
private _gangOwner = _group getVariable ["gang_owner",""];
if (!(_callerUID isEqualTo "SERVER") && {!(_callerUID isEqualTo _gangOwner)}) exitWith {
    diag_log format ["[SECURITY] Rejected TON_fnc_removeGang unauthorized caller=%1 owner=%2",_callerUID,_gangOwner];
};

_group setVariable ["gang_owner",nil,true];
["UPDATE gangs SET active=0 WHERE id=?",1,false,[_groupID]] call DB_fnc_asyncCall;

[_group] remoteExecCall ["life_fnc_gangDisbanded",(units _group)];
waitUntil {(units _group) isEqualTo []};
deleteGroup _group;