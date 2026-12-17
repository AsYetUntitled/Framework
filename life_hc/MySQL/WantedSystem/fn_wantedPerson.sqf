/*
    File: fn_wantedPerson.sqf
    Author: Bryan "Tonic" Boardwine"
    Database Persistence By: ColinM
    Assistance by: Paronity
    Stress Tests by: Midgetgrimm

    This file is for Nanou's HeadlessClient.

    Description:
    Fetches a specific person from the wanted array.
*/
params [
    ["_unit",objNull,[objNull]]
];
if (isNull _unit) exitWith {[]};

private _uid = getPlayerUID _unit;
private _query = "SELECT wantedID, wantedName, wantedBounty FROM wanted WHERE active=1 AND wantedID=?";
private _queryResult = [_query,2,false,[_uid]] call HC_fnc_asyncCall;

_queryResult;
