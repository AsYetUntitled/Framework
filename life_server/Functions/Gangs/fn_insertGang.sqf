#include "\life_server\script_macros.hpp"
/*
    File: fn_insertGang.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Inserts the gang into the database.
*/
private ["_query","_queryResult","_gangMembers","_group"];
params [
    ["_ownerID",objNull,[objNull]],
    ["_uid","",[""]],
    ["_gangName","",[""]]
];
_group = group _ownerID;

if (isNull _ownerID || _uid isEqualTo "" || _gangName isEqualTo "") exitWith {}; //Fail

private _callerUID = RPC_CALLER_UID;
if (!(_callerUID isEqualTo "SERVER") && {!(_callerUID isEqualTo _uid) || {!(owner _ownerID isEqualTo remoteExecutedOwner)}}) exitWith {
    diag_log format ["[SECURITY] Rejected TON_fnc_insertGang UID/owner spoof: caller=%1 target=%2",_callerUID,_uid];
};

_ownerID = owner _ownerID;
_gangName = [_gangName] call DB_fnc_mresString;
_query = "SELECT id FROM gangs WHERE name=? AND active=1";

_queryResult = [_query,2,false,[_gangName]] call DB_fnc_asyncCall;

//Check to see if the gang name already exists.
if (!(count _queryResult isEqualTo 0)) exitWith {
    [1,"There is already a gang created with that name please pick another name."] remoteExecCall ["life_fnc_broadcast",_ownerID];
    life_action_gangInUse = nil;
    _ownerID publicVariableClient "life_action_gangInUse";
};

_query = "SELECT id FROM gangs WHERE members LIKE ? AND active=1";

_queryResult = [_query,2,false,["%" + _uid + "%"]] call DB_fnc_asyncCall;

//Check to see if this person already owns or belongs to a gang.
if (!(count _queryResult isEqualTo 0)) exitWith {
    [1,"You are currently already active in a gang, please leave the gang first."] remoteExecCall ["life_fnc_broadcast",_ownerID];
    life_action_gangInUse = nil;
    _ownerID publicVariableClient "life_action_gangInUse";
};

//Check to see if a gang with that name already exists but is inactive.
_query = "SELECT id, active FROM gangs WHERE name=? AND active=0";

_queryResult = [_query,2,false,[_gangName]] call DB_fnc_asyncCall;
_gangMembers = [[_uid]] call DB_fnc_mresArray;

private _reactivatedID = -1;
if (!(count _queryResult isEqualTo 0)) then {
    _reactivatedID = _queryResult select 0;
    _query = "UPDATE gangs SET active=1, owner=?, members=? WHERE id=?";
    [_query,1,false,[_uid,_gangMembers,_reactivatedID]] call DB_fnc_asyncCall;
    _group setVariable ["gang_id",_reactivatedID,true];
} else {
    _query = "INSERT INTO gangs (owner, name, members) VALUES(?, ?, ?)";
    EXTDB_PROTO dbAsync [_query,[_uid,_gangName,_gangMembers],{
        params ["_ok","","_meta","_grp"];
        if (_ok && {!isNull _grp}) then {
            private _gid = _meta getOrDefault ["insertIdNum",-1];
            if (_gid isEqualType 0 && {_gid > 0}) then {
                _grp setVariable ["gang_id",_gid,true];
            };
        };
    },_group];
};

_group setVariable ["gang_name",_gangName,true];
_group setVariable ["gang_owner",_uid,true];
_group setVariable ["gang_bank",0,true];
_group setVariable ["gang_maxMembers",8,true];
_group setVariable ["gang_members",[_uid],true];
[_group] remoteExecCall ["life_fnc_gangCreated",_ownerID];
