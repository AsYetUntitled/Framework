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
EXTDB_PROTO dbAsync [_query,[_uid,_containerPos,_className,_dir],{
    params ["_ok","","_meta","_contObj"];
    if (_ok && {!isNull _contObj}) then {
        private _cid = _meta getOrDefault ["insertIdNum",-1];
        if (_cid isEqualType 0 && {_cid > 0}) then {
            _contObj setVariable ["container_id",_cid,true];
        };
    };
},_container];
