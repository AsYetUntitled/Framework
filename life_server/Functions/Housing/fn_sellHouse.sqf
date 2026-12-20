#include "\life_server\script_macros.hpp"
/*
    File: fn_sellHouse.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Used in selling the house, sets the owned to 0 and will cleanup with a
    stored procedure on restart.
*/
private ["_house","_houseID","_ownerID","_housePos","_query","_radius","_containers"];
_house = [_this,0,objNull,[objNull]] call BIS_fnc_param;
if (isNull _house) exitWith {systemChat ":SERVER:sellHouse: House is null";};

private _callerUID = RPC_CALLER_UID;
private _houseOwner = (_house getVariable ["house_owner",[""]]) param [0,"",[""]];
if (!(_callerUID isEqualTo "SERVER") && {!(_callerUID isEqualTo _houseOwner)}) exitWith {
    diag_log format ["[SECURITY] Rejected TON_fnc_sellHouse unauthorized caller=%1 owner=%2",_callerUID,_houseOwner];
};

_houseID = _house getVariable ["house_id",-1];
private _queryParams = [];
if (_houseID isEqualTo -1) then {
    _housePos = str (getPosATL _house);
    _ownerID = (_house getVariable "house_owner") select 0;
    _query = "UPDATE houses SET owned=0, pos='[]' WHERE pid=? AND pos=? AND owned=1";
    _queryParams = [_ownerID,_housePos];
} else {
    _query = "UPDATE houses SET owned=0, pos='[]' WHERE id=?";
    _queryParams = [_houseID];
};

_house setVariable ["house_id",nil,true];
_house setVariable ["house_owner",nil,true];
_house setVariable ["garageBought",false,true];

[_query,1,false,_queryParams] call DB_fnc_asyncCall;
_house setVariable ["house_sold",nil,true];
["CALL deleteOldHouses",1] call DB_fnc_asyncCall;
