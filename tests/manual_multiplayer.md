# Milestone 003.1A local-server test procedure

1. Open `STEAL-A-NIGHTMARE-Prototype-003.1A.rbxl` in Roblox Studio with the Rojo plugin connected to this project.
2. Select the **Test** tab, set **Clients** to 2, then choose **Start**. Confirm one server and two client windows appear.
3. In both clients, call `GetState`. Record distinct plot names and verify each profile starts with 100 coins, one Starter Egg entitlement, no creatures and no placements.
4. Hatch and place each bound starter. Confirm each client sees only their own inventory and only their own rate/coin changes. The other client's profile must remain unchanged.
5. Current production code has no ordinary-creature grant path. Record ordinary slot 2 placement/removal and cross-player inventory rejection as blocked follow-up work. Do not add fixtures to production source or profile data.
8. Close one client. Confirm the other player's plot, inventory and display remain. Rejoin with the same test account and record whether the memory adapter produces defaults. This is a same-process observation only, not durable rejoin acceptance.
8. Close both clients and stop the server. Confirm no runtime creature models or player-specific state were saved into the place.

The in-memory mock adapter does not retain profile data beyond its server process. Durable rejoin acceptance requires a separately authorized isolated DataStore setup. Do not use live player data for persistence tests.
