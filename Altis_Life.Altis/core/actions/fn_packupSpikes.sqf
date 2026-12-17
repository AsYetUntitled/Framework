/*
    File: fn_packupSpikes.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Packs up a deployed spike strip safely without duplication.
*/
private _nearSpikes = (nearestObjects [getPos player,["Land_Razorwire_F"],8]) select {(_x getVariable ["item",""]) isEqualTo "spikeDeployed"};
if (_nearSpikes isEqualTo []) exitWith {};

private _spikes = _nearSpikes select 0;
if (isNull _spikes) exitWith {};

_spikes setVariable ["item",nil,true];

if ([true,"spikeStrip",1] call life_fnc_handleInv) then {
    titleText [localize "STR_NOTF_SpikeStrip","PLAIN"];
    if (!isNil "life_action_spikeStripPickup") then {
        player removeAction life_action_spikeStripPickup;
        life_action_spikeStripPickup = nil;
    };
    deleteVehicle _spikes;
} else {
    _spikes setVariable ["item","spikeDeployed",true];
};
