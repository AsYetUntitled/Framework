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

private _callerUID = RPC_CALLER_UID;
if (!(_callerUID isEqualTo "SERVER") && {!(_callerUID isEqualTo _uid)}) exitWith {
    diag_log format ["[SECURITY] Rejected TON_fnc_addContainer UID spoof: caller=%1 target=%2",_callerUID,_uid];
};

_containerPos = str (getPosATL _container);
_className = typeOf _container;
_dir = str [vectorDir _container, vectorUp _container];

_query = "INSERT INTO containers (pid, pos, classname, inventory, gear, owned, dir) VALUES(?, ?, ?, '""[[],0]""', '""[]""', 1, ?)";
if (EXTDB_SETTING(getNumber,"DebugMode") isEqualTo 1) then {
    diag_log format ["Query: %1 | Params: %2",_query,[_uid,_containerPos,_className,_dir]];
};

EXTDB_PROTO dbAsync [_query,[_uid,_containerPos,_className,_dir],{
    params ["_ok","","_meta","_contObj"];
    if (_ok && {!isNull _contObj}) then {
        private _cid = _meta getOrDefault ["insertIdNum",-1];
        if (_cid isEqualType 0 && {_cid > 0}) then {
            _contObj setVariable ["container_id",_cid,true];
        };
    };
},_container];
