/*
    File: fn_wantedRemove.sqf
    Author: Bryan "Tonic" Boardwine"
    Database Persistence By: ColinM
    Assistance by: Paronity
    Stress Tests by: Midgetgrimm

    Description:
    Removes a person from the wanted list.
*/
private _uid = param [0,"",[""]];

if (_uid isEqualTo "") exitWith {}; //Bad data

private _query = "UPDATE wanted SET active=0, wantedCrimes='[]', wantedBounty=0 WHERE wantedID=?";
[_query,1,false,[_uid]] call DB_fnc_asyncCall;