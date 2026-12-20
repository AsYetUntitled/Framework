#include "..\..\script_macros.hpp"
/*
    File: fn_spikeStrip.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Creates a spike strip and preps it, cleaning up the pickup action once destroyed or packed up.
*/
if (!isNil "life_action_spikeStripDeploy" || {!isNull life_spikestrip}) exitWith {hint localize "STR_ISTR_SpikesDeployment";};
if (!isNil "life_action_spikeStripPickup") then {
    player removeAction life_action_spikeStripPickup;
    life_action_spikeStripPickup = nil;
};

private _spikeStrip = "Land_Razorwire_F" createVehicle [0,0,0];
_spikeStrip attachTo [player,[0,5.5,0]];
_spikeStrip setDir 90;
_spikeStrip setVariable ["item","spikeDeployed",true];

life_action_spikeStripDeploy = player addAction [
    localize "STR_ISTR_Spike_Place",
    {
        if (!isNull life_spikestrip) then {
            detach life_spikestrip;
            life_spikestrip = objNull;
        };
        if (!isNil "life_action_spikeStripDeploy") then {
            player removeAction life_action_spikeStripDeploy;
            life_action_spikeStripDeploy = nil;
        };
    },
    "",
    999,
    false,
    false,
    "",
    "!isNull life_spikestrip"
];
life_spikestrip = _spikeStrip;
waitUntil {isNull life_spikestrip || {!alive player}};

if (!isNil "life_action_spikeStripDeploy") then {
    player removeAction life_action_spikeStripDeploy;
    life_action_spikeStripDeploy = nil;
};
if (!alive player && {!isNull _spikeStrip}) exitWith {
    deleteVehicle _spikeStrip;
    life_spikestrip = objNull;
};
if (isNull _spikeStrip) exitWith {life_spikestrip = objNull;};

_spikeStrip setPos [(getPos _spikeStrip select 0),(getPos _spikeStrip select 1),0];
_spikeStrip setDamage 1;

life_action_spikeStripPickup = player addAction [
    localize "STR_ISTR_Spike_Pack",
    life_fnc_packupSpikes,
    "",
    0,
    false,
    false,
    "",
    "_spikes = (nearestObjects [getPos player,['Land_Razorwire_F'],8]) select {!isNil {_x getVariable 'item'}}; count _spikes > 0"
];

if (life_HC_isActive) then {
    [_spikeStrip] remoteExec ["HC_fnc_spikeStrip",HC_Life];
} else {
    [_spikeStrip] remoteExec ["TON_fnc_spikeStrip",RSERV];
};

// Clear the pickup action automatically once the spikestrip is triggered/deleted
_spikeStrip spawn {
    waitUntil {sleep 0.5; isNull _this};
    if (!isNil "life_action_spikeStripPickup") then {
        player removeAction life_action_spikeStripPickup;
        life_action_spikeStripPickup = nil;
    };
};
