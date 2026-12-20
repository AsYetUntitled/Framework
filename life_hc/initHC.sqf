#include "hc_macros.hpp"
/*
    File: fn_initHC.sqf
    Author: Nanou

    Description:
    Initialize the headless client.
*/
private ["_timeStamp","_extDBNotLoaded"];
if (EXTDB_SETTING(getNumber,"HeadlessSupport") isEqualTo 0) exitWith {};

_extDBNotLoaded = "";

life_save_civilian_position = if (LIFE_SETTINGS(getNumber,"save_civilian_position") isEqualTo 0) then {false} else {true};

private _dbName = EXTDB_SETTING(getText,"DatabaseName");

if (isNil {uiNamespace getVariable "life_sql_id"}) then {
    try {
        if (isNil {getDatabaseVersion}) then {
            throw "extDB4-HC: Extension not loaded. Ensure @extDB4 is loaded on the Headless Client with Intercept.";
        };
        private _protoId = getDatabaseRandomString 16;
        if (_protoId isEqualTo "") then {
            _protoId = format ["altislife_hc_%1", round (random 999999)];
        };
        if !(setDatabaseProfile _dbName) then {
            throw format ["extDB4-HC: Error with Database Connection for profile [%1] (check extdb4-conf.ini)", _dbName];
        };
        if !(_dbName setDatabaseProfileProtocol ["SQL", _protoId, "TEXT2"]) then {
            throw format ["extDB4-HC: Error attaching SQL protocol to profile [%1]", _dbName];
        };
        if !(dbPing _dbName) then {
            throw format ["extDB4-HC: Database health ping failed for profile [%1]", _dbName];
        };

        life_sql_id = compileFinal (str _protoId);
        uiNamespace setVariable ["life_sql_id", life_sql_id];

        private _lockCode = getDatabaseRandomString 32;
        if (_lockCode isEqualTo "") then {
            _lockCode = format ["lock_hc_%1_%2", round (random 999999), diag_tickTime];
        };
        _lockCode setDatabaseLock true;
        _lockCode = "";

        diag_log format ["extDB4-HC v%1: Connected to Database [%2]", getDatabaseVersion, _dbName];
    } catch {
        diag_log _exception;
        _extDBNotLoaded = [true, _exception];
    };
} else {
    life_sql_id = uiNamespace getVariable "life_sql_id";
    if (isNil {getDatabaseVersion} || {!(dbPing _dbName)}) then {
        private _errMsg = format ["extDB4-HC: Database connection lost for profile [%1]", _dbName];
        diag_log _errMsg;
        _extDBNotLoaded = [true, _errMsg];
    } else {
        diag_log format ["extDB4-HC v%1: Still Connected to Database [%2]", getDatabaseVersion, _dbName];
    };
};

if (_extDBNotLoaded isEqualType []) then {
    [] spawn {
        for "_i" from 0 to 1 step 0 do {
            [0,"There is a problem with the Headless Client, please contact an administrator."] remoteExecCall ["life_fnc_broadcast",RCLIENT];
            sleep 120;
        };
    };
};

if (_extDBNotLoaded isEqualType []) exitWith {}; //extDB4-HC did not fully initialize so terminate the rest of the initialization process.

["CALL resetLifeVehicles",1] call HC_fnc_asyncCall;
["CALL deleteDeadVehicles",1] call HC_fnc_asyncCall;
["CALL deleteOldHouses",1] call HC_fnc_asyncCall;
["CALL deleteOldGangs",1] call HC_fnc_asyncCall;

_timeStamp = diag_tickTime;
diag_log "----------------------------------------------------------------------------------------------------";
diag_log "------------------------------------ Starting Altis Life HC Init -----------------------------------";
diag_log format["-------------------------------------------- Version %1 -----------------------------------------",(LIFE_SETTINGS(getText,"framework_version"))];
diag_log "----------------------------------------------------------------------------------------------------";

[] execFSM "\life_hc\FSM\cleanup.fsm";

[] spawn HC_fnc_cleanup;

/* Initialize hunting zone(s) */
["hunting_zone",30] spawn HC_fnc_huntingZone;

// A list of allowed funcs to be passed on the hc (by external sources)
// Have to be written in only lower capitals
HC_MPAllowedFuncs = [
    "hc_fnc_insertrequest",
    "hc_fnc_insertvehicle",
    "hc_fnc_queryrequest",
    "hc_fnc_updatepartial",
    "hc_fnc_updaterequest",
    "hc_fnc_cleanup",
    "hc_fnc_huntingzone",
    "hc_fnc_setplaytime",
    "hc_fnc_getplaytime",
    "hc_fnc_insertgang",
    "hc_fnc_queryplayergang",
    "hc_fnc_removegang",
    "hc_fnc_updategang",
    "hc_fnc_addcontainer",
    "hc_fnc_addhouse",
    "hc_fnc_deletedbcontainer",
    "hc_fnc_fetchplayerhouses",
    "hc_fnc_housecleanup",
    "hc_fnc_sellhouse",
    "hc_fnc_sellhousecontainer",
    "hc_fnc_updatehousecontainers",
    "hc_fnc_updatehousetrunk",
    "hc_fnc_keymanagement",
    "hc_fnc_vehiclecreate",
    "hc_fnc_spawnvehicle",
    "hc_fnc_vehiclestore",
    "hc_fnc_chopshopsell",
    "hc_fnc_getvehicles",
    "hc_fnc_vehicledelete",
    "hc_fnc_vehicleupdate",
    "hc_fnc_jailsys",
    "hc_fnc_spikestrip",
    "hc_fnc_wantedadd",
    "hc_fnc_wantedbounty",
    "hc_fnc_wantedcrimes",
    "hc_fnc_wantedfetch",
    "hc_fnc_wantedperson",
    "hc_fnc_wantedprofupdate",
    "hc_fnc_wantedremove"
];

CONSTVAR(HC_MPAllowedFuncs);

[] spawn {
    for "_i" from 0 to 1 step 0 do {
        uiSleep 60;
        publicVariableServer "serv_sv_use";
    };
};

life_HC_isActive = true;
publicVariable "life_HC_isActive";
diag_log "----------------------------------------------------------------------------------------------------";
diag_log format ["                 End of Altis Life HC Init :: Total Execution Time %1 seconds ",(diag_tickTime) - _timeStamp];
diag_log "----------------------------------------------------------------------------------------------------";
