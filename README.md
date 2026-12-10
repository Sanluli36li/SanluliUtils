# SanluliUtils
![](https://cf.way2muchnoise.eu/short_1089806_downloads.svg)

This is a very lightweight AddOn that does not add any interface elements to the game. It uses the Blizzard Settings framework and is fully compatible with the game's new search function.  
[Curseforge](https://www.curseforge.com/wow/addons/sanluliutils)

Other Language README:  
[简体中文](README-zhCN.md)

## Features:

### General

- **Auto Repair**  
When opening the merchant interface, automatically repair all equipment. You can select use your money or priority use guild funds  
- **Auto Sell Junk**  
When opening the merchant interface, automatically sell the gray quality junk in your bags. Junk in bags marked as `Ignore this bag` is skipped.  
You can select:  
    - Sell 12 items per time, and they can be buyback
    - Sell all junk. Items exceeding 12 can't be buyback.
    - Sell all junk. When you sell at least two stacks of junk at a time, they will not appear in the buyback interface.  
- **Auto Input Confirm Text**  
Complete the input for you in some prompt boxes that need to enter the specified text. (Example: Enter \"DELETE\" to delete an item)  
Disabled by default, turn it on in the settings if you need it.  
![](https://img.nga.178.com/attachments/mon_202408/22/5kQ2u-456lK10T1kSe9-5g.jpg)
- **Auto Roll**
When your raid loots an item and waits for the roll, if you **can't Need** the item, roll automatically.  
By default it takes Transmogrify when available and Greed otherwise, and it can also be set to always Pass.  
For items you can Need, you still need to decide how to roll  
- **Faster Auto Loot** (Ported from mjbmitch's [AutoLootPlus](https://www.curseforge.com/wow/addons/auto-loot-plus))  
Auto loot will loot all items faster.  
- **Auto Combat Log**  
Turn the combat log on and off automatically for raids and dungeons, per difficulty. The logs are saved to `Logs/WoWCombatLog`.  
Only enable it when you actually need a log (e.g. for WarcraftLogs), and it does not work in instances with classic loot rules.  
- **Auto Cancel LFG Application**  
Cancel your application to a premade Mythic+ group automatically once all the roles you selected are already filled. Only works for Mythic Keystone dungeons.  
Because of Blizzard API limits the application is not canceled the moment the group fills up, but when you next select a group.  
- **Auto Unequip Teleport Equipment**  
Automatically unequip teleportation equipment after using it, and equip the previous item back. You are reminded to change it manually if there was no previous item.

### Blizzard UI  
- **Synchronize ActionBar Frame configuration**  
- **Synchronize Raid Frame configuration**  
The options of `Action Bar` page and `interface` -> `Raid Frame` group will be synced to your other characters.  
- **Force Show Extra-PowerBar Status.**  
Always show the text above when in some Boss Encounters or Areas that have an Extra-PowerBar.  
![](https://img.nga.178.com/attachments/mon_202408/22/5kQ2u-l2xxKaToS8e-27.jpg)  
- **Hide Action Bar Button Name**  
Hide the names of Macros, Equipment Sets, etc. on the Blizzard action bar.  
![](https://img.nga.178.com/attachments/mon_202408/22/5kQ2u-jxarK6T8S2y-1l.jpg)  
- **Hide Action Bar Hotkey**  
Hide the hotkey text on the Blizzard action bar.

### Addon Enhancements
- **Always Hide Simc Minimap Button**  
Hide the SimulationCraft minimap button. This option is only shown when SimulationCraft is installed.

### Social
- **Press "Tab" to switch chat types** (Creative from [rick33](https://nga.178.com/nuke.php?func=ucp&uid=39795)(NGA Forum))  
Press "Tab" key in the chat edit box to quickly switch between: "Say", "Party", "Raid", "Instance", "Guild", "Officer" channels(Only available in channels you join)  
- **Chat Hyperlink Enhancement**  
Show item icon, item level, item type and socket icons on item links in chat, and tint bind-on-equip / warbound items.  
Can also be applied to guild news.  
#### Friends List
- **Characters Name Class Color**  
Character names in friends list will be displayed in class color  
- **Hide friends' real names**  
Turns on the client's own name masking for Real ID and BattleTag names, so the friends list, unit menus and quick join show masked names. Only the display is changed, inviting and whispering still work.  
- **Hide BattleTag Suffix**  
Remove the `#1234` suffix from the BattleTag shown at the top of the friends list (or replace it with `#0000`).  
Useful to avoid leaking private information in live broadcasts and other occasions.

### Client
- **Reducing Violence**  
> Enable the built-in override archive in the client (by default, it is used for the Simplified Chinese client)  
>   
> Specific effect:  
> 1) When the player is resurrected, the skeleton left behind will be replaced by a grave.  
> 2) The undead model will have a complete skin  
> 3) Blood will be replaced with gray  
> And many more I didn't mention...  
>  
> If this option does not have an effect, you may need to change the game language to Simplified Chinese(简体中文) in BNET, then wait for the data to download and then change it back to your language  
- **Mature Language Filter**  
Only shown for Simplified Chinese clients that are not on the CN portal. Forces the `Social` -> `Profanity Filter` option, which the client normally keeps disabled for those clients.

### If you have any feature suggestions, please send an ISSUE.
