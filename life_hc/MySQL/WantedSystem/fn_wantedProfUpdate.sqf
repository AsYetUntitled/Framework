#include "\life_hc\hc_macros.hpp"
/*
    File: fn_wantedProfUpdate.sqf
    Author: [midgetgrimm]
    Persistence by: ColinM

    This file is for Nanou's HeadlessClient.

    Description:
    Updates name of player if they change profiles
*/
private ["_uid","_name","_query","_tickTime","_wantedCheck","_wantedQuery"];

_uid = [_this,0,"",[""]] call BIS_fnc_param;
_name = [_this,1,"",[""]] call BIS_fnc_param;
//Bad data check
if (_uid isEqualTo "" ||  _name isEqualTo "") exitWith {};

_wantedCheck = "SELECT wantedName FROM wanted WHERE wantedID=?";
_wantedQuery = [_wantedCheck,2,false,[_uid]] call HC_fnc_asyncCall;
if (_wantedQuery isEqualTo []) exitWith {};

if !(_name isEqualTo (_wantedQuery select 0)) then {
    _query = "UPDATE wanted SET wantedName=? WHERE wantedID=?";
    [_query,1,false,[_name,_uid]] call HC_fnc_asyncCall;
};
