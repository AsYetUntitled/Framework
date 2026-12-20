#include "\life_server\script_macros.hpp"
/*
    File: fn_updateGang.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Updates the gang information?
*/
private ["_groupID","_bank","_maxMembers","_members","_membersFinal","_query","_owner"];
params [
    ["_mode",0,[0]],
    ["_group",grpNull,[grpNull]]
];

if (isNull _group) exitWith {}; //FAIL

_groupID = _group getVariable ["gang_id",-1];
if (_groupID isEqualTo -1) exitWith {};

private _callerUID = RPC_CALLER_UID;
private _gangOwner = _group getVariable ["gang_owner",""];
private _gangMembers = _group getVariable ["gang_members",[]];
private _isMember = (_callerUID isEqualTo "SERVER") || {_callerUID isEqualTo _gangOwner} || {_callerUID in _gangMembers};

private _queryParams = [];
switch (_mode) do {
    case 0: {
        if (!(_callerUID isEqualTo "SERVER") && {!(_callerUID isEqualTo _gangOwner)}) exitWith {
            diag_log format ["[SECURITY] Rejected TON_fnc_updateGang(0) caller=%1 owner=%2",_callerUID,_gangOwner];
        };
        _bank = [(_group getVariable ["gang_bank",0])] call DB_fnc_numberSafe;
        _maxMembers = _group getVariable ["gang_maxMembers",8];
        _members = [(_group getVariable "gang_members")] call DB_fnc_mresArray;
        _owner = _group getVariable ["gang_owner",""];
        if (_owner isEqualTo "") exitWith {};

        _query = "UPDATE gangs SET bank=?, maxmembers=?, owner=? WHERE id=?";
        _queryParams = [_bank,_maxMembers,_owner,_groupID];
    };

    case 1: {
        if (!_isMember) exitWith {
            diag_log format ["[SECURITY] Rejected TON_fnc_updateGang(1) non-member caller=%1",_callerUID];
        };
        if (count _this <= 2) exitWith {
            private _funds = (_group getVariable ["gang_bank",0]) max 0;
            _query = "UPDATE gangs SET bank=? WHERE id=?";
            _queryParams = [([_funds] call DB_fnc_numberSafe),_groupID];
        };

        params [
            "",
            "",
            ["_deposit",false,[false]],
            ["_value",0,[0]],
            ["_unit",objNull,[objNull]],
            ["_cash",0,[0]]
        ];

        if (_value <= 0 || {_value > 999999} || {isNull _unit}) exitWith {};
        if (!(_callerUID isEqualTo "SERVER") && {!(owner _unit isEqualTo remoteExecutedOwner)}) exitWith {
            diag_log format ["[SECURITY] Rejected TON_fnc_updateGang(1) unit spoof caller=%1",_callerUID];
        };

        private _funds = _group getVariable ["gang_bank",0];
        if (_deposit) then {
            _funds = _funds + _value;
            _group setVariable ["gang_bank",_funds,true];
            [1,"STR_ATM_DepositSuccessG",true,[_value]] remoteExecCall ["life_fnc_broadcast",remoteExecutedOwner];
        } else {
            if (_value > _funds) exitWith {
                [1,"STR_ATM_NotEnoughFundsG",true] remoteExecCall ["life_fnc_broadcast",remoteExecutedOwner];
                breakOut "";
            };
            _funds = _funds - _value;
            _group setVariable ["gang_bank",_funds,true];
            [_value] remoteExecCall ["life_fnc_gangBankResponse",remoteExecutedOwner];
            _cash = _cash + _value;
        };
        if (LIFE_SETTINGS(getNumber,"player_moneyLog") isEqualTo 1) then {
            if (LIFE_SETTINGS(getNumber,"battlEye_friendlyLogging") isEqualTo 1) then {
                diag_log (format [localize "STR_DL_ML_withdrewGang_BEF",_value,[_funds] call life_fnc_numberText,[0] call life_fnc_numberText,[_cash] call life_fnc_numberText]);
            } else {
                diag_log (format [localize "STR_DL_ML_withdrewGang",name _unit,(getPlayerUID _unit),_value,[_funds] call life_fnc_numberText,[0] call life_fnc_numberText,[_cash] call life_fnc_numberText]);
            };
        };
        _query = "UPDATE gangs SET bank=? WHERE id=?";
        _queryParams = [([_funds] call DB_fnc_numberSafe),_groupID];
        [getPlayerUID _unit,side _unit,(_cash max 0),0] call DB_fnc_updatePartial;
    };

    case 2: {
        if (!(_callerUID isEqualTo "SERVER") && {!(_callerUID isEqualTo _gangOwner)}) exitWith {
            diag_log format ["[SECURITY] Rejected TON_fnc_updateGang(2) caller=%1 owner=%2",_callerUID,_gangOwner];
        };
        _query = "UPDATE gangs SET maxmembers=? WHERE id=?";
        _queryParams = [(_group getVariable ["gang_maxMembers",8]),_groupID];
    };

    case 3: {
        if (!_isMember) exitWith {
            diag_log format ["[SECURITY] Rejected TON_fnc_updateGang(3) caller=%1",_callerUID];
        };
        _owner = _group getVariable ["gang_owner",""];
        if (_owner isEqualTo "") exitWith {};
        _query = "UPDATE gangs SET owner=? WHERE id=?";
        _queryParams = [_owner,_groupID];
    };

    case 4: {
        _members = _group getVariable ["gang_members",[]];
        if !(_members isEqualType []) exitWith {};
        _maxMembers = _group getVariable ["gang_maxMembers",8];
        if (count _members > _maxMembers) then {
            _membersFinal = [];
            for "_i" from 0 to (_maxMembers - 1) do {
                _membersFinal pushBack (_members select _i);
            };
        } else {
            _membersFinal = _members;
        };
        _membersFinal = [_membersFinal] call DB_fnc_mresArray;
        _query = "UPDATE gangs SET members=? WHERE id=?";
        _queryParams = [_membersFinal,_groupID];
    };
};

if (!isNil "_query") then {
    [_query,1,false,_queryParams] call DB_fnc_asyncCall;
};
