#include "\life_server\script_macros.hpp"
/*
    File: fn_spikeStrip.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Monitors a deployed spike strip on the server and pops tires of moving vehicles that cross it.
*/
private _spikeStrip = param [0,objNull,[objNull]];
if (isNull _spikeStrip) exitWith {};

private _nearVehicles = [];
waitUntil {
    uiSleep 0.05;
    _nearVehicles = (nearestObjects [getPos _spikeStrip,["Car"],5]) select {abs (speed _x) > 3};
    !(_nearVehicles isEqualTo []) || {isNull _spikeStrip}
};

if (isNull _spikeStrip) exitWith {};
private _vehicle = _nearVehicles param [0,objNull];
if (isNull _vehicle) exitWith {deleteVehicle _spikeStrip;};

[_vehicle] remoteExec ["life_fnc_spikeStripEffect",_vehicle];
deleteVehicle _spikeStrip;
