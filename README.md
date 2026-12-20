[![|Solid](http://i.imgur.com/pL3heId.png)](https://github.com/AsYetUntitled/Framework/)

AsYetUntitled, formerly <b>Altis Life RPG</b> and <b>ARMARPGLIFE</b> is a roleplay framework for ArmA III originally made by <b>TAW_Tonic</b>.

This Github is not currently associated with any forums.

![Validation](https://github.com/AsYetUntitled/Framework/workflows/Validation/badge.svg?branch=v5.X.X)

# Features:

  - Police, Civ and Medic roles 
  - Banking System
  - Virtual Item system 
  - Vitem shops, vehicle shops, weapon shops, clothing stores etc. 
  - Housing System 
  - Persistent wanted system
  - Native **[extDB4](https://github.com/Ni1kko/extDB4)** database engine (Intercept + MariaDB prepared statements, zero 10 KB cap, zero `call compile`)
  - Many more.

# Database Setup (extDB4):
  1. Import `altislife.sql` into your MariaDB / MySQL server.
  2. Install `@extDB4` on your server (and Headless Client if `HeadlessSupport = 1`). See the **[extDB4 Wiki](https://github.com/Ni1kko/extDB4/wiki/Installation)**.
  3. Copy `extdb4-conf.ini.example` to `@extDB4/intercept/extdb4-conf.ini` and update your `[altislife]` credentials (matching `CfgServer::DatabaseName` in `Altis_Life.Altis/description.ext`).
  4. Launch with `-serverMod=@extDB4;@life_server` (and `-mod=@extDB4;@life_hc` on Headless Clients).

# License: 
Altis Life RPG by AsYetUntitled is licensed under a [Creative Commons Attribution-NonCommercial-NoDerivs 4.0 International License](http://creativecommons.org/licenses/by-nc-nd/4.0/deed.en_US)

# Links:
  - Discord: https://discord.gg/ajGUDSH
  - Forums: TBD
  - Wiki: https://github.com/AsYetUntitled/Framework/wiki 
  - Releases (Stable Builds): https://github.com/AsYetUntitled/Framework/releases

<p align="center">
    <a href="https://discord.gg/ajGUDSH">
        <img src="https://img.shields.io/badge/Discord-Join%20chat%20→-738bd7.svg" alt="Join the chat at https://discord.gg/ajGUDSH">
    </a>
</p>
