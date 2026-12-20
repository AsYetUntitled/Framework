#include "\life_hc\hc_macros.hpp"
/*
    File: fn_insertVehicle.sqf
    Author: Bryan "Tonic" Boardwine

    This file is for Nanou's HeadlessClient.

    Description:
    Inserts the vehicle into the database and stamps its unique DB ID onto dbInfo when provided.
*/
params [
    ["_uid","",[""]],
    ["_side","",[""]],
    ["_type","",[""]],
    ["_className","",[""]],
    ["_color",-1,[0]],
    ["_plate",-1,[0]],
    ["_vehicle",objNull,[objNull]]
];

//Stop bad data being passed.
if (_uid isEqualTo "" || _side isEqualTo "" || _type isEqualTo "" || _className isEqualTo "" || _color isEqualTo -1 || _plate isEqualTo -1) exitWith {};

private _query = "INSERT INTO vehicles (side, classname, type, pid, alive, active, inventory, color, plate, gear, damage) VALUES (?, ?, ?, ?, 1, 1, '""[[],0]""', ?, ?, '""[]""', '""[]""')";
private _params = [_side,_className,_type,_uid,_color,_plate];

if (!isNull _vehicle) then {
    EXTDB_PROTO dbAsync [_query,_params,{
        params ["_ok","","_meta","_ctx"];
        _ctx params ["_veh","_uid","_plate"];
        if (_ok && {!isNull _veh}) then {
            private _vid = _meta getOrDefault ["insertIdNum",-1];
            if (_vid isEqualType 0 && {_vid > 0}) then {
                _veh setVariable ["dbInfo",[_uid,_plate,_vid],true];
            };
        };
    },[_vehicle,_uid,_plate]];
} else {
    [_query,1,false,_params] call HC_fnc_asyncCall;
};
