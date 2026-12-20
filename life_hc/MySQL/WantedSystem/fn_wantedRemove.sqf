/*
    File: fn_wantedRemove.sqf
    Author: Bryan "Tonic" Boardwine"
    Database Persistence By: ColinM
    Assistance by: Paronity
    Stress Tests by: Midgetgrimm

    This file is for Nanou's HeadlessClient.

    Description:
    Removes a person from the wanted list.
*/
private ["_uid","_query"];
_uid = [_this,0,"",[""]] call BIS_fnc_param;
if (_uid isEqualTo "") exitWith {}; //Bad data

_query = "UPDATE wanted SET active=0, wantedCrimes='[]', wantedBounty=0 WHERE wantedID=?";
[_query,1,false,[_uid]] call HC_fnc_asyncCall;
