# Transmog outfits in WoW Forever: research notes

For the OutfitsPanel addon.

## Source and confidence

No Blizzard UI source is readable on this machine. Everything here comes from `strings` on `Wow.exe` (`.../Battle.net/drive_c/Program Files (x86)/World of Warcraft/_forever_/Wow.exe`): API names, `Usage:` signatures, event names, enum members.

- **Known:** a name exists, and the argument names in its `Usage:` line.
- **Unknown:** return values, behavior, and when the server accepts a call. Check in-game with `/dump`.
- **From the user:** creating an outfit costs gold and is done at the transmogrifier NPC.

## Model

Outfits are saved server-side per character (`C_TransmogOutfitInfo`). The older `C_TransmogSets`, custom sets and `customset:` links still exist.

- Ids: `outfitID`, `playerFacingOutfitIndex` (the number shown in the UI).
- Three "current" outfits: **active** (`GetActiveOutfitID`), **displayed** (worn), **viewed** (open in the transmog window, `GetCurrentlyViewedOutfitID`).
- Locked outfits: `IsLockedOutfit`.
- Limits: `GetMaxNumberOfUsableOutfits`, `GetMaxNumberOfTotalOutfitsForSource(source)`, `GetNumberOfOutfitsUnlockedForSource(source)`.
- Cost: `GetNextOutfitCost`, `GetPendingTransmogCost`, `IsUsableDiscountAvailable`; outfit flag `PlayerPurchased`.
- NPC: `C_Transmog.IsAtTransmogNPC`, `IsTransmogEnabled`, `InTransmogEvent`.
- Creating and editing are staged and then committed (transaction kinds `CreateOutfitInfo`, `UpdateOutfitInfo`, `UpdateSlots`, `UpdateSituations`, `AddOutfitAndUpdateSlots`). `AddNewOutfit` takes no cost argument, so payment is presumably taken at commit.
- `ChangeToOutfit` is Blizzard-UI only: addon calls fail with "only available to the Blizzard UI". Outfits can be held on the cursor (`PickupOutfit`, cursor type `Outfit`) and placed on action bars; OutfitsPanel equips through a reserved action slot. Related: `C_ActionBar.IsEquippedGearOutfitAction`, event `TRANSMOG_DISPLAYED_OUTFIT_CHANGED`.
- Switching/clearing the displayed outfit: the client defines `EQUIP_TRANSMOG_OUTFIT_MANUAL_SPELL_ID` and `CLEAR_TRANSMOG_OUTFIT_MANUAL_SPELL_ID`, which suggests it goes through a server spell. Restrictions unknown.
- Situations (auto-switch triggers): spec, talent loadout, equipment set, time of day, weather, movement (unmounted, ground mount, swimming), location, form, event outfit.
- Slots include WeaponMainHand, WeaponOffHand, WeaponRanged, Tabard, ShoulderLeft; slots can have options, secondary slots, illusions and sheathe categories.

## Functions (`C_TransmogOutfitInfo`)

Read
- `GetOutfitsInfo()`
- `GetOutfitInfo(outfitID)`
- `GetOutfitInfoByPlayerFacingIndex(index)`
- `GetOutfitInfoByName(name)`
- `GetActiveOutfitID`
- `GetCurrentlyViewedOutfitID`
- `IsLockedOutfit(outfitID)`
- `IsEquippedGearOutfitLocked`
- `IsEquippedGearOutfitDisplayed`
- `IsValidTransmogOutfitName(name)`
- limits and cost functions above

Switch displayed outfit
- `ChangeToOutfit(playerFacingOutfitIndex, allowRemoveOutfit)`
- `ChangeDisplayedOutfit(outfitID, trigger, toggleLock, allowRemoveOutfit)`
- `ClearDisplayedOutfit(trigger, toggleLock)`

Create, edit, pay (NPC)
- `AddNewOutfit(name, icon)`
- `CommitOutfitInfo(outfitID, name, icon)`
- `ChangeViewedOutfit(outfitID)`
- `ClearOutfit`
- `PickupOutfit(outfitID)`
- `SetOutfitToOutfit(outfitID)`
- `SetOutfitToSet(setID)`
- `SetOutfitToCustomSet(id)`
- `SetPendingTransmog(slot, type, option, transmogID, displayType)`
- `RevertPendingTransmog(slot, type, option)`
- `ClearAllPendingTransmogs`
- `CommitAndApplyAllPending(useAvailableDiscount)`
- `HasPendingOutfitTransmogs`

Situations
- `GetOutfitSituation(option)`
- `GetOutfitSituationsEnabled`
- `SetOutfitSituationsEnabled(enabled)`
- `UpdatePendingSituation(option, value)`
- `HasPendingOutfitSituations`
- `CommitPendingSituations`
- `ClearAllPendingSituations`
- `ResetOutfitSituations`
- `GetUISituationCategoriesAndOptions`

Slots
- `GetViewedOutfitSlotInfo(slot, type, option)`
- `GetSlotGroupInfo`
- `GetAllSlotLocationInfo`
- `GetLinkedSlotInfo(slot)`
- `GetOptionsForSlot(slot)`
- `GetSecondarySlotState(slot, option)`
- `SetSecondarySlotState(slot, option, state)`
- `SlotHasSecondary(slot)`
- `SetViewedOptionForSlot(slot, option)`
- `SetPendingTransmogSheatheCategory(slot, option, category)`
- `GetTransmogOutfitSlotFromInventorySlot(inventorySlot)`
- `GetTransmogOutfitSlotForInventoryType(inventoryType)`
- `IsSlotWeaponSlot(slot)`
- `CanPlayerTransmogSlot(slot)`
- `GetCollectionInfoForSlotAndOption(slot, option, collectionType)`
- `GetEquippedSlotOptionFromTransmogSlot(slot)`
- `GetSourceIDsForSlot(setID, slot)`
- `GetSetSourcesForSlot(setID, slot)`
- `GetUnassignedAtlasForSlot(slot)`
- `GetUnassignedDisplayAtlasForSlot(slot)`

Field names seen (struct membership not verified): `outfitID`, `name`, `icon`, `playerFacingOutfitIndex`, `isEventOutfit`, `situationCategories`, `hasPending`, `isTransmogrified`, `canTransmogrify`, `errorText`, `appearanceSlotInfo`, `illusionSlotInfo`, `primarySlotInfo`, `secondarySlotInfo`, `collectionType`, `isWeapon`, `isSecondary`, `sheatheCategory`, `slotName`, `option`.

## Events

- `TRANSMOG_OUTFITS_CHANGED`
- `VIEWED_TRANSMOG_OUTFIT_CHANGED`
- `VIEWED_TRANSMOG_OUTFIT_SLOT_REFRESH`
- `VIEWED_TRANSMOG_OUTFIT_SLOT_SAVE_SUCCESS`
- `VIEWED_TRANSMOG_OUTFIT_SLOT_OPTION_CHANGED`
- `VIEWED_TRANSMOG_OUTFIT_SITUATIONS_CHANGED`
- `VIEWED_TRANSMOG_OUTFIT_SECONDARY_SLOTS_CHANGED`
- `TRANSMOG_CUSTOM_SETS_CHANGED`
- `TRANSMOGRIFY_OPEN`
- `TRANSMOGRIFY_CLOSE`
- `TRANSMOGRIFY_UPDATE`
- `TRANSMOGRIFY_ITEM_UPDATE`
- `TRANSMOGRIFY_SUCCESS`
- `TRANSMOG_COLLECTION_UPDATED`
- `TRANSMOG_COLLECTION_ITEM_UPDATE`

## To check in-game

- `/dump C_TransmogOutfitInfo.GetOutfitsInfo()` and `GetOutfitInfo(id)`: the real result shape.
- Whether using an outfit from an action slot works away from the NPC, and whether it is free.
- What `trigger` and `toggleLock` take.
- Which frame hosts the transmog UI, if the button should open it.

## Re-extracting

```
strings -n 5 "<path>/Wow.exe" > wow_strings.txt
grep -n "C_TransmogOutfitInfo" wow_strings.txt
```
