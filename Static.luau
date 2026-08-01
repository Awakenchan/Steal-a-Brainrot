local ReplicatedStorage = cloneref(game:GetService("ReplicatedStorage"))
local NetFolder = ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Net")

local NamePattern = "^[%w_]+/[%w_/%.]+$"
local Skip = { Sounds = true, Settings = true, Meshes = true, PurchasedBaseSkins = true, Animations = true }

local KnownSignatures = {
	["07205405-20ce-4948-b0dd-36b680f698e9"] = { { "PlotClient", 1220, 12 }, { "PlotClient", 1251, 11 }, { "PlotClient", 1327, 6 } },
	["3ba148c9-7ed6-4675-93f8-9f7c356a2c54"] = { { "PlotClient", 675, 13 }, { "PlotClient", 904, 2 } },
	["9ceddac0-775c-4449-ae9e-6fff3792c8a1"] = { { "AnimalController", 79, 8 }, { "AnimalController", 106, 4 }, { "AnimalController", 139, 2 } },
	["AdminPanelService/DealWithThis"] = { { "AdminPanelController", 260, 8 } },
	["AdminPanelService/OpenUI"] = { { "AdminPanelController", 260, 1 } },
	["AdminPanelService/PlaceCooldownFromChat"] = { { "AdminPanelController", 260, 3 } },
	["AssetStreamService/Ack"] = { { "AssetStreamController", 77, 5 } },
	["AssetStreamService/Request"] = { { "AssetStreamController", 77, 3 } },
	["BackroomsService/RequestBuySpeed"] = { { "Backrooms", 419, 7 }, { "Backrooms", 498, 2 } },
	["BackroomsService/RequestOwnedSpeedTier"] = { { "Backrooms", 419, 11 }, { "Backrooms", 588, 1 } },
	["BackroomsService/UpdateOwnedSpeedTier"] = { { "Backrooms", 419, 10 } },
	["BaseIndexService/Claim"] = { { "BaseIndexController", 152, 13 }, { "BaseIndexController", 155, 14 }, { "BaseIndexController", 244, 1 } },
	["BrainrotTraderService/Animation"] = { { "BrainrotTraderController", 595, 15 }, { "BrainrotTraderController", 692, 2 } },
	["BrainrotTraderService/Delivery"] = { { "BrainrotTraderController", 595, 12 }, { "BrainrotTraderController", 656, 4 }, { "BrainrotTraderController", 660, 3 } },
	["BrainrotTraderService/Fetch"] = { { "BrainrotTraderController", 595, 21 } },
	["BrainrotTraderService/Return"] = { { "BrainrotTraderController", 290, 15 }, { "BrainrotTraderController", 451, 3 } },
	["BrainrotTraderService/Trade"] = { { "BrainrotTraderController", 290, 18 }, { "BrainrotTraderController", 560, 1 } },
	["BrainrotTraderService/Update"] = { { "BrainrotTraderController", 595, 17 } },
	["ChatService/ChatMessage"] = { { "ChatController", 31, 5 } },
	["ConfirmationService/Show"] = { { "ConfirmationController", 162, 1 }, { "ConfirmationController", 163, 2 } },
	["CraftingMachineService/Claim"] = { { "CraftingMachineController", 547, 14 }, { "CraftingMachineController", 610, 5 }, { "CraftingMachineController", 641, 3 } },
	["CraftingMachineService/CraftNow"] = { { "CraftingMachineController", 547, 15 }, { "CraftingMachineController", 610, 6 }, { "CraftingMachineController", 641, 4 } },
	["CraftingMachineService/Delivery"] = { { "CraftingMachineController", 547, 17 }, { "CraftingMachineController", 663, 3 }, { "CraftingMachineController", 664, 3 } },
	["CraftingMachineService/Fetch"] = { { "CraftingMachineController", 547, 26 } },
	["CraftingMachineService/Return"] = { { "CraftingMachineController", 281, 17 }, { "CraftingMachineController", 412, 3 } },
	["CraftingMachineService/Start"] = { { "CraftingMachineController", 281, 19 }, { "CraftingMachineController", 476, 1 } },
	["CraftingMachineService/Update"] = { { "CraftingMachineController", 547, 22 } },
	["CrystalEventService/Spin"] = { { "CrystalEventController", 151, 16 }, { "CrystalEventController", 280, 2 } },
	["DuelsMachineMatchService/SelectBrainrot/Vote"] = { { "DuelsMachineMatchController", 399, 1 } },
	["DuelsMachineService/AcceptInvite"] = { { "DuelsMachineController", 378, 7 }, { "DuelsMachineController", 381, 7 }, { "DuelsMachineController", 423, 8 } },
	["DuelsMachineService/CreateInvite"] = { { "DuelsMachineController", 378, 1 } },
	["DuelsMachineService/Invite"] = { { "DuelsMachineController", 80, 1 } },
	["DuelsMachineService/Reconnect"] = { { "DuelsMachineController", 378, 9 }, { "DuelsMachineController", 472, 6 } },
	["DuelsMachineService/ReconnectWarn"] = { { "DuelsMachineController", 378, 13 }, { "DuelsMachineController", 472, 5 } },
	["DuelsMachineService/SearchUser"] = { { "DuelsMachineController", 92, 13 }, { "DuelsMachineController", 283, 4 }, { "DuelsMachineController", 313, 1 } },
	["EggrotHunt/HarpPlay"] = { { "HarpVisuals", 18, 2 } },
	["EggrotHunt/VolcanoLaunch"] = { { "VolcanoVisuals", 16, 3 } },
	["EventService/4th of July/CreateFirework"] = { { "4th of July", 37, 9 } },
	["EventService/4th of July/ExplodeTraitEffect"] = { { "4th of July", 229, 1 } },
	["EventService/AyMiGatito/Burst"] = { { "Ay Mi Gatito", 766, 17 } },
	["EventService/Bombardiro Crocodilo/Explode"] = { { "Bombardiro Crocodilo", 241, 8 } },
	["EventService/Bombardiro Crocodilo/SpawnBomb"] = { { "Bombardiro Crocodilo", 241, 2 } },
	["EventService/Brazil/Burst"] = { { "Brazil", 85, 7 } },
	["EventService/Brazil/Focus"] = { { "Brazil", 85, 19 }, { "Brazil", 212, 9 }, { "Brazil", 244, 11 } },
	["EventService/Bubblegum/EmitBurst"] = { { "Bubblegum", 90, 1 } },
	["EventService/Bubblegum/RollAnimation"] = { { "Bubblegum", 90, 3 } },
	["EventService/Chicleteira Bicicleteira/Burst"] = { { "Chicleteira Bicicleteira", 264, 1 } },
	["EventService/Chicleteira Bicicleteira/SpawnChicleteira"] = { { "Chicleteira Bicicleteira", 264, 4 } },
	["EventService/Concert/Shoot"] = { { "Concert", 44, 16 }, { "Concert", 113, 10 } },
	["EventService/Crab Rave/Hit"] = { { "Crab Rave", 586, 2 } },
	["EventService/Divine/Hit"] = { { "Divine", 31, 6 } },
	["EventService/Dul Dul Dul/Burst"] = { { "Dul Dul Dul", 418, 3 } },
	["EventService/Easter/Burst"] = { { "Easter", 297, 1 } },
	["EventService/EggrotHunt/ClaimCoin"] = { { "CoinVisuals", 200, 1 }, { "CoinVisuals", 361, 5 } },
	["EventService/EggrotHunt/DestroyCoin"] = { { "CoinVisuals", 200, 12 } },
	["EventService/EggrotHunt/GoldEggReward"] = { { "CoinVisuals", 200, 13 } },
	["EventService/EggrotHunt/SpawnCoin"] = { { "CoinVisuals", 200, 9 } },
	["EventService/Eid/Burst"] = { { "Eid", 163, 1 } },
	["EventService/Extinct/Burst"] = { { "Extinct", 52, 1 } },
	["EventService/FatSammy/Delivery"] = { { "FatSammy", 218, 12 }, { "FatSammy", 260, 8 }, { "FatSammy", 261, 8 } },
	["EventService/FatSammy/PlayEatAnimation"] = { { "FatSammy", 47, 8 } },
	["EventService/FatSammy/PlaySpawnSequence"] = { { "FatSammy", 47, 12 } },
	["EventService/Gingerbread Town/Burst"] = { { "Gingerbread Town", 411, 1 } },
	["EventService/Gingerbread Town/CollectCandy"] = { { "Gingerbread Town", 51, 15 }, { "Gingerbread Town", 266, 3 } },
	["EventService/Gingerbread Town/CreateRings"] = { { "Gingerbread Town", 51, 6 } },
	["EventService/Gingerbread Town/DestroyRings"] = { { "Gingerbread Town", 51, 8 } },
	["EventService/Gingerbread Town/UpdateRide"] = { { "Gingerbread Town", 51, 5 } },
	["EventService/Glitch/HoleEffect"] = { { "Glitch", 45, 1 } },
	["EventService/Graveyard/Burst"] = { { "Graveyard", 150, 16 } },
	["EventService/Graveyard/DigCollectVFX"] = { { "Graveyard", 150, 14 } },
	["EventService/Graveyard/DigEnd"] = { { "Graveyard", 150, 13 }, { "Graveyard", 153, 13 }, { "Graveyard", 215, 14 } },
	["EventService/Graveyard/DigStart"] = { { "Graveyard", 150, 2 } },
	["EventService/Graveyard/PlayGraveyardAnimation"] = { { "Graveyard", 150, 18 } },
	["EventService/Indonesia/Burst"] = { { "Indonesia", 158, 8 } },
	["EventService/John Pork/Burst"] = { { "John Pork", 96, 1 } },
	["EventService/Karkerkar Kurkur/Spawn"] = { { "Karkerkar Kurkur", 374, 1 } },
	["EventService/Laser City/Burst"] = { { "Laser City", 45, 6 } },
	["EventService/Los Matteos/CreateLightningBolt"] = { { "Los Matteos", 155, 21 } },
	["EventService/Meowl/Burst"] = { { "Meowl", 203, 1 } },
	["EventService/Mexico/Burst"] = { { "Mexico", 105, 15 } },
	["EventService/Mygame43/CreateLightningOrb"] = { { "Mygame43", 77, 12 } },
	["EventService/North Pole/Burst"] = { { "North Pole", 688, 19 } },
	["EventService/North Pole/CandyCaneAnimation"] = { { "North Pole", 688, 15 } },
	["EventService/North Pole/Delivery"] = { { "North Pole", 295, 19 }, { "North Pole", 515, 4 } },
	["EventService/North Pole/DestroyGift"] = { { "North Pole", 688, 14 } },
	["EventService/North Pole/GiftBurst"] = { { "North Pole", 688, 1 } },
	["EventService/North Pole/Grab"] = { { "North Pole", 295, 13 }, { "North Pole", 357, 2 }, { "North Pole", 358, 2 } },
	["EventService/North Pole/OpenGift"] = { { "North Pole", 688, 13 }, { "North Pole", 770, 9 }, { "North Pole", 874, 1 } },
	["EventService/North Pole/PointArrow"] = { { "North Pole", 295, 9 } },
	["EventService/North Pole/SpawnBrainrot"] = { { "North Pole", 295, 22 }, { "North Pole", 545, 6 }, { "North Pole", 552, 7 } },
	["EventService/North Pole/SpawnGift"] = { { "North Pole", 688, 8 } },
	["EventService/North Pole/StartTransition"] = { { "North Pole", 295, 4 } },
	["EventService/North Pole/StopTransition"] = { { "North Pole", 295, 6 } },
	["EventService/Rain/Hit"] = { { "Rain", 102, 1 } },
	["EventService/Rip My Granny/Burst"] = { { "Rip My Granny", 226, 10 } },
	["EventService/Rip My Granny/Projectile"] = { { "Rip My Granny", 226, 1 } },
	["EventService/Sammyni Spyderini/Burst"] = { { "Sammyni Spyderini", 355, 2 } },
	["EventService/Skibidi/Burst"] = { { "Skibidi", 215, 4 } },
	["EventService/Skibidi/SpawnSkibidi"] = { { "Skibidi", 215, 1 } },
	["EventService/Snow/Hit"] = { { "Snow", 94, 1 } },
	["EventService/Spain/Burst"] = { { "Spain", 113, 10 } },
	["EventService/St Patricks/ClaimGoldCoin"] = { { "St Patricks", 160, 7 }, { "St Patricks", 280, 9 }, { "St Patricks", 349, 18 } },
	["EventService/St Patricks/DestroyGoldCoin"] = { { "St Patricks", 160, 14 } },
	["EventService/St Patricks/Hit"] = { { "St Patricks", 160, 1 } },
	["EventService/St Patricks/SpawnGoldCoin"] = { { "St Patricks", 160, 11 } },
	["EventService/Starfall/CreateStar"] = { { "Starfall", 115, 1 } },
	["EventService/Starfall/ExplodeStar"] = { { "Starfall", 115, 4 } },
	["EventService/Strawberry/Burst"] = { { "Strawberry", 197, 1 } },
	["EventService/SummerHour/Burst"] = { { "Summer Hour", 266, 11 } },
	["EventService/SummerHour/Projectile"] = { { "Summer Hour", 266, 1 } },
	["EventService/Trick or Treat/BrainrotCandyAnimation"] = { { "Trick or Treat", 60, 15 } },
	["EventService/Trick or Treat/BrainrotHitAnimation"] = { { "Trick or Treat", 60, 14 } },
	["EventService/Trick or Treat/Burst"] = { { "Trick or Treat", 304, 1 } },
	["EventService/Trick or Treat/PlayerCandyAnimation"] = { { "Trick or Treat", 60, 20 } },
	["EventService/Trick or Treat/ScreenCandyAnimation"] = { { "Trick or Treat", 60, 17 } },
	["EventService/UFO/AbductionBurst"] = { { "UFO", 190, 7 }, { "UFOVisuals", 18, 7 } },
	["EventService/UFO/Spawned"] = { { "UFO", 190, 9 } },
	["EventService/Valentines/Hit"] = { { "Valentines", 103, 1 } },
	["EventService/Water/Burst"] = { { "Water", 294, 1 } },
	["EventService/Winter Hour/Burst"] = { { "Winter Hour", 98, 1 } },
	["EventService/Winter Hour/ClaimCandyCane"] = { { "Winter Hour", 98, 7 }, { "Winter Hour", 217, 6 }, { "Winter Hour", 246, 13 } },
	["EventService/Winter Hour/DestroyCandyCane"] = { { "Winter Hour", 98, 14 } },
	["EventService/Winter Hour/SpawnCandyCane"] = { { "Winter Hour", 98, 12 } },
	["EventService/WitchingHour/Burst"] = { { "Witching Hour", 84, 8 } },
	["EventService/WitchingHour/Projectile"] = { { "Witching Hour", 84, 1 } },
	["InventoryService/Sort"] = { { "Satchel", 400, 6 }, { "Satchel", 442, 2 }, { "Satchel", 614, 1 } },
	["Leaderboard/GetCountryLeaderboard"] = { { "LeaderboardController", 285, 2 }, { "LeaderboardController", 294, 3 } },
	["Leaderboard/GetDisplayNames"] = { { "LeaderboardController", 329, 17 } },
	["Leaderboard/GetTopFriends"] = { { "LeaderboardController", 247, 2 }, { "LeaderboardController", 254, 3 } },
	["Leaderboard/GetTopPlayers"] = { { "LeaderboardController", 309, 1 }, { "LeaderboardController", 311, 2 } },
	["Leaderboard/ReplicateCountryUpdate"] = { { "LeaderboardController", 329, 14 } },
	["Leaderboard/ReplicateDisplayNames"] = { { "LeaderboardController", 329, 16 } },
	["Leaderboard/ReplicateUpdate"] = { { "LeaderboardController", 329, 12 } },
	["LiveSoccerEvent/Burst"] = { { "LiveSoccerEventController", 154, 1 } },
	["LiveSoccerEvent/MiniEvent"] = { { "LiveSoccerEventController", 154, 4 } },
	["Liveboard/ClaimEntry"] = { { "LiveboardController", 243, 7 }, { "LiveboardController", 250, 5 } },
	["Liveboard/GetEntries"] = { { "LiveboardController", 243, 14 }, { "LiveboardController", 250, 12 }, { "LiveboardController", 308, 1 } },
	["Liveboard/NewEntry"] = { { "LiveboardController", 243, 5 }, { "LiveboardController", 250, 3 } },
	["MerchantService/Animation"] = { { "MerchantController", 111, 31 }, { "MerchantController", 380, 2 } },
	["MerchantService/Buy"] = { { "MerchantController", 111, 20 }, { "MerchantController", 278, 1 } },
	["MerchantService/SetFocused"] = { { "MerchantController", 111, 5 }, { "MerchantController", 116, 1 }, { "MerchantController", 120, 1 } },
	["NotificationService/Notify"] = { { "NotificationController", 160, 7 } },
	["PhantomEventService/Spin"] = { { "PhantomEventController", 143, 14 }, { "PhantomEventController", 266, 2 } },
	["PinataService/Blink"] = { { "PinataController", 27, 1 } },
	["PinataService/Burst"] = { { "PinataController", 27, 3 } },
	["PinataService/DestroyGear"] = { { "PinataController", 27, 14 } },
	["PinataService/Hit"] = { { "PinataController", 27, 5 } },
	["PinataService/PickGear"] = { { "PinataController", 27, 13 }, { "PinataController", 50, 6 }, { "PinataController", 122, 1 } },
	["PinataService/SpawnGear"] = { { "PinataController", 27, 8 } },
	["PlotService/CashCollected"] = { { "FTUEController", 35, 7 }, { "FTUEController", 38, 11 } },
	["PlotService/ClaimBase"] = { { "PlotController", 134, 1 }, { "BasePreviewController", 602, 7 }, { "BasePreviewController", 609, 5 } },
	["PlotService/ClaimCoins"] = { { "PlotClient", 1220, 9 }, { "PlotClient", 1251, 8 }, { "PlotClient", 1292, 4 } },
	["PlotService/Open"] = { { "PlotController", 134, 3 }, { "PlotClient", 675, 7 }, { "PlotClient", 864, 1 } },
	["PlotService/Sell"] = { { "PlotClient", 675, 11 }, { "PlotClient", 874, 6 } },
	["PlotService/ToggleFriends"] = { { "PlotClient", 1220, 20 }, { "PlotClient", 1251, 21 }, { "PlotClient", 1490, 6 } },
	["PoleGameService/Blink"] = { { "PoleGameController", 26, 1 } },
	["PoleGameService/Burst"] = { { "PoleGameController", 26, 3 } },
	["PoleGameService/DestroyGear"] = { { "PoleGameController", 26, 11 } },
	["PoleGameService/PickGear"] = { { "PoleGameController", 26, 10 }, { "PoleGameController", 37, 6 }, { "PoleGameController", 109, 1 } },
	["PoleGameService/SpawnGear"] = { { "PoleGameController", 26, 5 } },
	["RodsShopService/RequestEquip"] = { { "RodsShopController", 57, 10 }, { "RodsShopController", 111, 11 }, { "RodsShopController", 126, 3 } },
	["RodsShopService/UpdateEquippedRod"] = { { "RodsShopController", 155, 11 } },
	["RodsShopService/UpdateOwnedRods"] = { { "RodsShopController", 155, 9 } },
	["SantaMerchantService/Animation"] = { { "SantaMerchantController", 108, 38 } },
	["SantaMerchantService/Buy"] = { { "SantaMerchantController", 108, 17 }, { "SantaMerchantController", 193, 1 } },
	["SantaMerchantService/CollectGoldElf"] = { { "SantaMerchantController", 108, 35 } },
	["SantaMerchantService/SetFocused"] = { { "SantaMerchantController", 108, 5 }, { "SantaMerchantController", 113, 1 }, { "SantaMerchantController", 117, 1 } },
	["SettingsService/ToggleSetting"] = { { "TradeController", 441, 16 }, { "TradeController", 749, 5 }, { "TradeController", 777, 2 } },
	["ShopService/Purchase"] = { { "ShopController", 419, 15 }, { "ShopController", 443, 10 }, { "ShopController", 512, 2 } },
	["ShopService/ShopOpened"] = { { "ShopController", 1620, 49 }, { "ShopController", 2475, 1 } },
	["SingletonBrainrotMutations/RequestPair"] = { { "GlossaryController", 317, 2 }, { "GlossaryController", 776, 2 }, { "GlossaryController", 792, 13 } },
	["Snapshot/RealiableChannel"] = { { "Snapshot", 115, 4 }, { "Snapshot", 199, 3 } },
	["Snapshot/UnrealiableChannel"] = { { "Snapshot", 115, 5 }, { "Snapshot", 139, 6 } },
	["SoccerStadium/Aim"] = { { "Soccer", 101, 20 }, { "Soccer", 389, 4 } },
	["SoccerStadium/MiniEvent"] = { { "Soccer", 101, 15 } },
	["SoccerStadium/Strike"] = { { "Soccer", 101, 17 } },
	["SoccerStadium/StrikeHit"] = { { "Soccer", 101, 18 }, { "Soccer", 373, 4 }, { "Soccer", 378, 3 } },
	["SoundService/PlayClientSound"] = { { "SoundController", 443, 1 } },
	["StealService/Grab"] = { { "PlotClient", 675, 3 }, { "PlotClient", 814, 1 }, { "PlotClient", 860, 1 } },
	["StealService/StealingSuccess"] = { { "FTUEController", 35, 5 }, { "FTUEController", 38, 8 } },
	["StockEventService/ListItems"] = { { "ClientAPI", 51, 2 } },
	["StockEventService/Redeem"] = { { "ClientAPI", 35, 1 } },
	["StockEventService/Return"] = { { "ClientAPI", 39, 1 } },
	["StockEventService/SetFocused"] = { { "ClientAPI", 43, 1 } },
	["TeleportService/Reconnect"] = { { "InputController", 46, 3 }, { "InputController", 56, 2 } },
	["ThanksgivingTurkeyService/Despawn"] = { { "ThanksgivingTurkeyController", 23, 9 } },
	["ThanksgivingTurkeyService/PlayAnimation"] = { { "ThanksgivingTurkeyController", 23, 11 } },
	["ThanksgivingTurkeyService/Spawn"] = { { "ThanksgivingTurkeyController", 23, 6 } },
	["ThanksgivingTurkeyService/UpdateAnimation"] = { { "ThanksgivingTurkeyController", 23, 12 } },
	["ThanksgivingTurkeyService/UpdateHealthBar"] = { { "ThanksgivingTurkeyController", 23, 10 } },
	["Tools/Equip"] = { { "Satchel", 367, 2 }, { "Satchel", 384, 2 }, { "Satchel", 400, 24 } },
	["TradePlazaPortalService/Teleport"] = { { "TradePlazaPortalController", 92, 13 }, { "TradePlazaPortalController", 162, 6 }, { "TradePlazaPortalController", 176, 5 } },
	["TradePlazaPreview/Confirm"] = { { "BasePreviewController", 363, 10 } },
	["TradePlazaPreview/Start"] = { { "BasePreviewController", 363, 4 } },
	["TradePlazaPreview/Stop"] = { { "BasePreviewController", 585, 3 } },
	["TradePlazaPreview/Template"] = { { "BasePreviewController", 363, 12 }, { "BasePreviewController", 524, 4 }, { "BasePreviewController", 529, 4 } },
	["TradeService/Accept"] = { { "TradeController", 1197, 23 }, { "TradeController", 1219, 25 }, { "TradeController", 2129, 3 } },
	["TradeService/AcceptInvite"] = { { "TradeController", 1096, 6 }, { "TradeController", 1100, 6 }, { "TradeController", 1140, 7 } },
	["TradeService/AddBrainrot"] = { { "TradeController", 221, 1 } },
	["TradeService/AddItem"] = { { "TradeController", 291, 1 }, { "TradeController", 351, 1 } },
	["TradeService/CancelTrade"] = { { "TradeController", 1197, 22 }, { "TradeController", 1219, 23 }, { "TradeController", 2111, 3 } },
	["TradeService/CreateInvite"] = { { "TradeController", 1096, 1 } },
	["TradeService/DeclineInvite"] = { { "TradeController", 1096, 8 }, { "TradeController", 1100, 8 }, { "TradeController", 1172, 6 } },
	["TradeService/GetTradeHistory"] = { { "TradeController", 441, 20 }, { "TradeController", 1002, 4 }, { "TradeController", 1011, 1 } },
	["TradeService/HistoryUpdated"] = { { "TradeController", 441, 21 } },
	["TradeService/Invite"] = { { "TradeController", 412, 1 } },
	["TradeService/InviteResult"] = { { "TradeController", 2211, 1 } },
	["TradeService/Ready"] = { { "TradeController", 1197, 24 }, { "TradeController", 1219, 26 }, { "TradeController", 2129, 4 } },
	["TradeService/RemoveBrainrot"] = { { "TradeController", 228, 1 } },
	["TradeService/RemoveItem"] = { { "TradeController", 298, 1 }, { "TradeController", 358, 1 } },
	["TradeService/SearchUser"] = { { "TradeController", 441, 12 }, { "TradeController", 650, 7 }, { "TradeController", 688, 1 } },
	["TradeService/SendChatMessage"] = { { "TradeController", 1197, 12 }, { "TradeController", 1219, 11 }, { "TradeController", 1468, 4 } },
	["TraitIncubatorService/Grab"] = { { "TraitIncubatorController", 285, 12 }, { "TraitIncubatorController", 345, 5 }, { "TraitIncubatorController", 354, 2 } },
	["TraitIncubatorService/Place"] = { { "TraitIncubatorController", 285, 9 }, { "TraitIncubatorController", 291, 8 }, { "TraitIncubatorController", 292, 8 } },
	["TraitIncubatorService/Swap"] = { { "TraitIncubatorController", 285, 8 }, { "TraitIncubatorController", 291, 7 }, { "TraitIncubatorController", 292, 7 } },
	["TsunamiEventService/BuySpeedUpgrade"] = { { "TsunamiEventController", 202, 8 }, { "TsunamiEventController", 237, 1 } },
	["TsunamiEventService/Kill"] = { { "TsunamiEventController", 50, 9 }, { "TsunamiEventController", 113, 9 } },
	["TsunamiEventService/ToggleSlowmode"] = { { "TsunamiEventController", 202, 4 }, { "TsunamiEventController", 219, 1 } },
	["TutorialService/FinishTutorial"] = { { "FTUEController", 35, 8 }, { "FTUEController", 38, 12 }, { "FTUEController", 121, 4 } },
	["TutorialService/StartTutorial"] = { { "FTUEController", 35, 11 } },
	["ValentinesShopService/Gift"] = { { "ValentinesShopController", 480, 7 }, { "ValentinesShopController", 496, 8 }, { "ValentinesShopController", 532, 1 } },
	["ValentinesShopService/GiftNotify"] = { { "ValentinesShopController", 1787, 2 } },
	["ValentinesShopService/OpenGift"] = { { "ValentinesShopController", 622, 6 }, { "ValentinesShopController", 637, 6 }, { "ValentinesShopController", 669, 1 } },
	["ValentinesShopService/SearchUser"] = { { "ValentinesShopController", 750, 13 }, { "ValentinesShopController", 947, 6 }, { "ValentinesShopController", 982, 1 } },
	["WorldBrainrotService/Drop"] = { { "WorldBrainrotController", 108, 5 }, { "WorldBrainrotController", 111, 2 } },
	["WorldBrainrotService/Grab"] = { { "WorldBrainrotController", 119, 10 }, { "WorldBrainrotController", 145, 15 }, { "WorldBrainrotController", 162, 18 } },
	["a0e78691-cb9b-4efc-ac08-9c06fea70059"] = { { "AdminPanelController", 130, 7 } },
	["f40f7d9e-2f0d-4167-b250-899273f46874"] = { { "AnimalPrompt", 89, 4 }, { "AnimalPrompt", 133, 3 } },
}
local IsNetChild = {}
for _, Child in NetFolder:GetChildren() do
	IsNetChild[Child] = true
end

local Remotes = {}
local Signatures = {}
local Entries = {}
local SeenRemote = {}

local function CollectNames(Target, Depth)
	local Names = {}

	local Ok, Constants = pcall(getconstants or debug.getconstants, Target)
	if Ok and type(Constants) == "table" then
		for _, Value in Constants do
			if type(Value) == "string" and Value:match(NamePattern) and not Skip[Value:match("^([%w_]+)/")] then
				Names[#Names + 1] = Value
			end
		end
	end

	if Depth < 2 and typeof(getprotos or debug.getprotos) == "function" then
		local Fine, Protos = pcall(getprotos or debug.getprotos, Target)
		if Fine and type(Protos) == "table" then
			for _, Proto in Protos do
				for _, Name in CollectNames(Proto, Depth + 1) do
					Names[#Names + 1] = Name
				end
			end
		end
	end

	return Names
end

for _, Value in getgc(true) do
	if typeof(Value) == "function" then
		local Ok, Source = pcall(debug.info, Value, "s")
		if Ok and type(Source) == "string" and Source ~= "" and not Source:find("Packages.Net.Net", 1, true) then
			local Fine, Upvalues = pcall(getupvalues or debug.getupvalues, Value)
			if Fine and type(Upvalues) == "table" then
				local _, Line = pcall(debug.info, Value, "l")
				local Found = {}

				for Slot, Upvalue in Upvalues do
					if typeof(Upvalue) == "Instance" and IsNetChild[Upvalue] then
						Found[#Found + 1] = Upvalue
						Signatures[`{Source}|{Line}|{Slot}`] = Upvalue
					end
				end

				if #Found > 0 then
					local Names = CollectNames(Value, 0)

					if #Found == #Names then
						for Index = 1, #Found do
							if Remotes[Names[Index]] == nil then
								Remotes[Names[Index]] = Found[Index]
							end
						end
					end

					for _, Remote in Found do
						if not SeenRemote[Remote] then
							SeenRemote[Remote] = true
							Entries[#Entries + 1] = {
								Remote = Remote,
								Source = Source,
								Line = Line,
								Names = Names,
							}
						end
					end
				end
			end
		end
	end
end

for Name, Candidates in KnownSignatures do
	if Remotes[Name] == nil then
		for _, Signature in Candidates do
			for Key, Remote in Signatures do
				local Source, Line, Slot = Key:match("^(.-)|(.-)|(.-)$")
				if Source:find(Signature[1], 1, true) and tonumber(Line) == Signature[2] and tonumber(Slot) == Signature[3] then
					Remotes[Name] = Remote
					break
				end
			end
			if Remotes[Name] then
				break
			end
		end
	end
end

local Cloned = {}

local function GetRemoteEvent(Name)
	local Remote = Remotes[Name]
	if not Remote then
		return nil, nil
	end

	local Reference = Cloned[Remote]
	if not Reference then
		Reference = cloneref(Remote)
		Cloned[Remote] = Reference
	end

	return Reference, Remote.Name
end

local function FireRemote(Name, ...)
	local Remote = GetRemoteEvent(Name)
	if not Remote then
		return false
	end

	if Remote:IsA("RemoteFunction") then
		return true, Remote:InvokeServer(...)
	end

	Remote:FireServer(...)
	return true
end

local function GetSignature(Pattern, Index)
	local Hits = {}
	local Needle = string.lower(Pattern)

	for _, Entry in Entries do
		if string.find(string.lower(Entry.Source), Needle, 1, true) then
			Hits[#Hits + 1] = Entry
		end
	end

	local Entry = Hits[Index]
	if not Entry then
		return nil
	end

	for Key, Remote in Signatures do
		if Remote == Entry.Remote then
			local Source, Line, Slot = Key:match("^(.-)|(.-)|(.-)$")
			return { Source:match("[^%.]+$") or Source, tonumber(Line), tonumber(Slot) }, Entry
		end
	end

	return nil, Entry
end

local function ListRemotes(Pattern)
	local Result = {}
	local Needle = Pattern and string.lower(Pattern) or nil

	for Name, Remote in Remotes do
		if not Needle or string.find(string.lower(Name), Needle, 1, true) then
			Result[#Result + 1] = { Name = Name, Hash = Remote.Name, Class = Remote.ClassName }
		end
	end

	table.sort(Result, function(Left, Right)
		return Left.Name < Right.Name
	end)

	return Result
end

local function ListUnnamed(Pattern)
	local Result = {}
	local Needle = Pattern and string.lower(Pattern) or nil

	for _, Entry in Entries do
		local Named = false
		for _, Remote in Remotes do
			if Remote == Entry.Remote then
				Named = true
				break
			end
		end

		if not Named and (not Needle or string.find(string.lower(Entry.Source), Needle, 1, true)) then
			Result[#Result + 1] = {
				Source = Entry.Source,
				Line = Entry.Line,
				Hash = Entry.Remote.Name,
				Class = Entry.Remote.ClassName,
			}
		end
	end

	return Result
end

local function DumpSignatures()
	local Lines = { "local KnownSignatures = {" }
	local Ordered = {}

	for Name, Remote in Remotes do
		for Key, Candidate in Signatures do
			if Candidate == Remote then
				local Source, Line, Slot = Key:match("^(.-)|(.-)|(.-)$")
				Ordered[#Ordered + 1] = `\t["{Name}"] = \{ "{Source:match("[^%.]+$") or Source}", {Line}, {Slot} },`
				break
			end
		end
	end

	table.sort(Ordered)

	for _, Line in Ordered do
		Lines[#Lines + 1] = Line
	end

	Lines[#Lines + 1] = "}"
	Lines[#Lines + 1] = ""
	Lines[#Lines + 1] = "-- unresolved"

	for _, Entry in Entries do
		local Named = false
		for _, Remote in Remotes do
			if Remote == Entry.Remote then
				Named = true
				break
			end
		end

		if not Named then
			for Key, Candidate in Signatures do
				if Candidate == Entry.Remote then
					local Source, Line, Slot = Key:match("^(.-)|(.-)|(.-)$")
					Lines[#Lines + 1] = `\t["?"] = \{ "{Source:match("[^%.]+$") or Source}", {Line}, {Slot} }, -- {Entry.Remote.ClassName}`
					break
				end
			end
		end
	end

	local Text = table.concat(Lines, "\n")

	if typeof(writefile) == "function" then
		writefile("net_signatures.lua", Text)
	end

	if typeof(setclipboard) == "function" then
		setclipboard(Text)
	end

	return Text
end

getgenv().DumpSignatures = DumpSignatures
getgenv().GetRemoteEvent = GetRemoteEvent
getgenv().FireRemote = FireRemote
getgenv().GetSignature = GetSignature
getgenv().ListRemotes = ListRemotes
getgenv().ListUnnamed = ListUnnamed
getgenv().NetRemotes = Remotes
getgenv().NetSignatures = Signatures
getgenv().NetEntries = Entries
return {
	`FireRemote("PlotService/ClaimCoins", 1)`,
	`FireRemote("PlotService/ClaimCoins", 2)`,
	`FireRemote("PlotService/Sell", 1)`,
	`FireRemote("PlotService/Open", 1)`,
	`FireRemote("StealService/Grab", "Grab", 1)`,
	`FireRemote("StealService/Grab", "Place", 1)`,
	`FireRemote("PlotService/ToggleFriends")`,
	`FireRemote("ShopService/Purchase", ProductId, OwnerUserId)`,
	`FireRemote("StealService/Steal", workspace:GetServerTimeNow() + 31, "cda5c764-d4e3-45c4-94e4-53a538347590", PlotName, 1)`,
	`FireRemote("StealService/Check", "0fca7b2e-7e6b-40c5-bb10-4469a82a9ab3")`,
}
