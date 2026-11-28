-- Outfits Panel: a button on the character screen, left of the arrow that
-- shows/hides the character stats, toggling a panel beside the character frame
-- that lists the player's transmog outfits; clicking one equips it.
--
-- Equipping is Blizzard-UI only (C_TransmogOutfitInfo.ChangeToOutfit can't be
-- called by an addon), so it goes through the action bar like an outfit
-- button there: the clicked outfit is placed in one reserved action slot and
-- the row's secure button uses that slot.
local ADDON, ns = ...

local CLICK_SOUND = (SOUNDKIT and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON) or 856
local function Click() PlaySound(CLICK_SOUND, "Master") end

local ROW_HEIGHT = 24
local TAB_ICON = "Interface\\Icons\\INV_Chest_Cloth_17"

local DEFAULTS = {
	slot = 180,              -- the action slot the outfit to equip is put in (the last one)
	closeAfterEquip = false,
	showTooltips = true,
	width = 220,             -- the panel's width
	maxHeight = 340,         -- taller lists scroll
	favorites = {},          -- ["Name-Realm"] = { [outfitID] = true }
}
local OutfitInfo = C_TransmogOutfitInfo
local pane, rows, placedID, placedSlot = nil, {}, nil, nil
local db = CopyTable(DEFAULTS)

function ns.GetDB() return db end

-- Favorites are kept per character (outfit IDs belong to one character)
local function Favorites()
	local key = UnitName("player") .. "-" .. GetRealmName()
	db.favorites[key] = db.favorites[key] or {}
	return db.favorites[key]
end

local function Print(msg)
	DEFAULT_CHAT_FRAME:AddMessage("|cff33ff99Outfits Panel:|r " .. msg)
end

---------------------------------------------------------------------------
-- Outfit data
---------------------------------------------------------------------------

-- The list's entries may be info tables or outfit IDs: read either
local function Normalize(entry)
	if type(entry) == "number" then
		entry = OutfitInfo.GetOutfitInfo(entry)
	end
	if type(entry) ~= "table" then return end
	return {
		id = entry.outfitID or entry.id,
		index = entry.playerFacingOutfitIndex,
		name = entry.name or "?",
		icon = entry.icon,
	}
end

local function GetOutfits()
	local list = {}
	local raw = OutfitInfo and OutfitInfo.GetOutfitsInfo and OutfitInfo.GetOutfitsInfo()
	if type(raw) ~= "table" then return list end
	for _, entry in pairs(raw) do
		local outfit = Normalize(entry)
		if outfit then list[#list + 1] = outfit end
	end
	local favorites = Favorites()
	table.sort(list, function(a, b)
		local fa, fb = favorites[a.id] and true or false, favorites[b.id] and true or false
		if fa ~= fb then return fa end
		if a.index and b.index and a.index ~= b.index then return a.index < b.index end
		return (a.id or 0) < (b.id or 0)
	end)
	return list
end

-- Puts the outfit in the reserved action slot (the row's secure button then
-- uses it). Not possible in combat.
local function PlaceOutfit(outfit)
	if InCombatLockdown() or not outfit.id then return end
	if placedID == outfit.id and placedSlot == db.slot and GetActionInfo(db.slot) then return end
	ClearCursor()
	local ok = pcall(OutfitInfo.PickupOutfit, outfit.id)
	if ok and GetCursorInfo() then
		PlaceAction(db.slot)
		placedID, placedSlot = outfit.id, db.slot
	else
		Print("could not pick up the outfit.")
	end
	ClearCursor()
end

---------------------------------------------------------------------------
-- The list pane
---------------------------------------------------------------------------

local Refresh   -- (defined below; the row's star uses it)

local function GetRow(i)
	local row = rows[i]
	if row then return row end
	row = CreateFrame("Button", nil, pane.content, "SecureActionButtonTemplate")
	row:SetHeight(ROW_HEIGHT)
	row:SetPoint("TOPLEFT", 0, -(i - 1) * ROW_HEIGHT)
	row:SetPoint("RIGHT", pane.content, "RIGHT")
	row.icon = row:CreateTexture(nil, "ARTWORK")
	row.icon:SetSize(ROW_HEIGHT - 4, ROW_HEIGHT - 4)
	row.icon:SetPoint("LEFT", 2, 0)
	row.star = CreateFrame("Button", nil, row)
	row.star:SetSize(16, 16)
	row.star:SetPoint("RIGHT", -2, 0)
	row.star.icon = row.star:CreateTexture(nil, "ARTWORK")
	row.star.icon:SetAllPoints()
	if C_Texture.GetAtlasInfo("auctionhouse-icon-favorite") then
		row.star.icon:SetAtlas("auctionhouse-icon-favorite")
	else
		row.star.icon:SetTexture("Interface\\Common\\FavoritesIcon")
	end
	row.star:SetScript("OnClick", function(self)
		Click()
		local favorites, id = Favorites(), self:GetParent().outfit.id
		favorites[id] = not favorites[id] or nil
		Refresh()
	end)
	row.star:SetScript("OnEnter", function(self)
		if not db.showTooltips then return end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetText(Favorites()[self:GetParent().outfit.id] and "Remove from favorites" or "Add to favorites")
		GameTooltip:Show()
	end)
	row.star:SetScript("OnLeave", GameTooltip_Hide)
	row.text = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	row.text:SetPoint("LEFT", row.icon, "RIGHT", 6, 0)
	row.text:SetPoint("RIGHT", row.star, "LEFT", -4, 0)
	row.text:SetJustifyH("LEFT")
	row.highlight = row:CreateTexture(nil, "HIGHLIGHT")
	row.highlight:SetAllPoints()
	row.highlight:SetColorTexture(1, 1, 1, 0.12)
	row.active = row:CreateTexture(nil, "BACKGROUND")
	row.active:SetAllPoints()
	row.active:SetColorTexture(1, 0.82, 0, 0.18)
	row:RegisterForClicks("LeftButtonUp")
	row:SetAttribute("useOnKeyDown", false)
	row:SetAttribute("type", "action")
	row:SetAttribute("action", db.slot)
	row:SetScript("PreClick", function(self)
		Click()
		PlaceOutfit(self.outfit)
	end)
	row:SetScript("PostClick", function()
		if db.closeAfterEquip and not InCombatLockdown() then pane:Hide() end
	end)
	row:SetScript("OnEnter", function(self)
		if not db.showTooltips then return end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetText(self.outfit.name)
		GameTooltip:AddLine("Click to equip this outfit.", 1, 1, 1)
		GameTooltip:AddLine(("Uses action slot %d."):format(db.slot), 0.6, 0.6, 0.6)
		GameTooltip:Show()
	end)
	row:SetScript("OnLeave", GameTooltip_Hide)
	rows[i] = row
	return row
end

function Refresh()
	if not pane or not pane:IsShown() then return end
	-- (settings changed in the options: out of combat, as the panel is open)
	pane:SetWidth(db.width)
	for _, row in ipairs(rows) do
		if row:GetAttribute("action") ~= db.slot then row:SetAttribute("action", db.slot) end
	end
	if not (OutfitInfo and OutfitInfo.GetOutfitsInfo) then
		pane.empty:SetText("Outfits are not available.")
		pane.empty:Show()
		return
	end
	local outfits = GetOutfits()
	local activeID = OutfitInfo.GetActiveOutfitID and OutfitInfo.GetActiveOutfitID()
	for i, outfit in ipairs(outfits) do
		local row = GetRow(i)
		row.outfit = outfit
		row.icon:SetTexture(outfit.icon or TAB_ICON)
		row.text:SetText(outfit.name)
		row.active:SetShown(outfit.id ~= nil and outfit.id == activeID)
		local favorite = Favorites()[outfit.id]
		row.star.icon:SetDesaturated(not favorite)
		row.star.icon:SetAlpha(favorite and 1 or 0.35)
		row:Show()
	end
	for i = #outfits + 1, #rows do rows[i]:Hide() end
	pane.content:SetHeight(math.max(#outfits * ROW_HEIGHT, 1))
	-- (as tall as the list, up to a limit)
	pane:SetHeight(math.min(math.max(#outfits * ROW_HEIGHT + 16, 56), db.maxHeight))
	pane.empty:SetText("No outfits.")
	pane.empty:SetShown(#outfits == 0)
end

local EVENTS = { "TRANSMOG_OUTFITS_CHANGED", "TRANSMOG_DISPLAYED_OUTFIT_CHANGED", "TRANSMOGRIFY_SUCCESS",
	"PLAYER_REGEN_DISABLED", "GLOBAL_MOUSE_DOWN" }

local toggleButton   -- the button that opens the panel

local function CreatePane(parent)
	pane = CreateFrame("Frame", "OutfitsPanelPane", parent)
	pane:Hide()
	local scroll = CreateFrame("ScrollFrame", "OutfitsPanelScroll", pane, "UIPanelScrollFrameTemplate")
	scroll:SetPoint("TOPLEFT", 4, -8)
	scroll:SetPoint("BOTTOMRIGHT", -26, 8)
	pane.content = CreateFrame("Frame", nil, scroll)
	pane.content:SetSize(1, 1)
	scroll:SetScrollChild(pane.content)
	scroll:SetScript("OnSizeChanged", function(_, w) pane.content:SetWidth(w) end)
	pane.empty = pane:CreateFontString(nil, "ARTWORK", "GameFontDisable")
	pane.empty:SetPoint("TOP", 0, -20)
	-- Only listens while it is on screen
	pane:SetScript("OnShow", function(self)
		for _, e in ipairs(EVENTS) do self:RegisterEvent(e) end
		Refresh()
	end)
	pane:SetScript("OnHide", function(self) self:UnregisterAllEvents() end)
	pane:SetScript("OnEvent", function(self, event)
		if event == "PLAYER_REGEN_DISABLED" then
			-- (the rows are secure buttons: the panel is closed for combat)
			self:Hide()
		elseif event == "GLOBAL_MOUSE_DOWN" then
			-- a click outside the panel closes it (the button toggles it itself)
			if not (self:IsMouseOver() or (toggleButton and toggleButton:IsMouseOver())) then self:Hide() end
		else
			Refresh()
		end
	end)
	return pane
end

---------------------------------------------------------------------------
-- Panel and its button on the character frame
---------------------------------------------------------------------------

local function Setup()
	local toggle = CharacterFrameRightPaneToggleButton   -- (the arrow that shows/hides the character stats)
	if pane or not (CharacterFrame and toggle) then return end

	-- (a sibling of the arrow, above it: parented to the character frame it sat under the pane's background)
	local button = CreateFrame("Button", "OutfitsPanelToggle", toggle:GetParent() or CharacterFrame)
	toggleButton = button
	button:SetSize(22, 22)
	button:SetFrameStrata(toggle:GetFrameStrata())
	button:SetFrameLevel(toggle:GetFrameLevel() + 5)
	button:SetPoint("RIGHT", toggle, "LEFT", -4, 0)
	button.icon = button:CreateTexture(nil, "ARTWORK")
	button.icon:SetAllPoints()
	button.icon:SetTexture(TAB_ICON)
	button.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
	button:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
	button:SetScript("OnClick", function()
		Click()
		if not InCombatLockdown() then pane:SetShown(not pane:IsShown()) end
	end)
	button:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetText("Outfits")
		GameTooltip:Show()
	end)
	button:SetScript("OnLeave", GameTooltip_Hide)

	-- The panel drops down from the button, on a dark background
	CreatePane(CharacterFrame)
	pane:SetSize(db.width, 56)   -- (the height follows the list: Refresh)
	pane:SetFrameStrata("DIALOG")
	pane:SetPoint("TOPLEFT", button, "BOTTOMLEFT", 0, -2)
	local border = pane:CreateTexture(nil, "BACKGROUND", nil, -2)
	border:SetAllPoints()
	border:SetColorTexture(0.35, 0.35, 0.4, 1)
	local bg = pane:CreateTexture(nil, "BACKGROUND", nil, -1)
	bg:SetPoint("TOPLEFT", 1, -1)
	bg:SetPoint("BOTTOMRIGHT", -1, 1)
	bg:SetColorTexture(0.04, 0.04, 0.06, 0.97)
	CharacterFrame:HookScript("OnHide", function() pane:Hide() end)
end

-- Called by the options
function ns.ApplySettings()
	Refresh()
end

local loader = CreateFrame("Frame")
loader:RegisterEvent("PLAYER_LOGIN")
loader:SetScript("OnEvent", function(self)
	self:UnregisterAllEvents()
	OutfitsPanelDB = OutfitsPanelDB or {}
	db = OutfitsPanelDB
	for k, v in pairs(DEFAULTS) do
		if db[k] == nil then db[k] = v end
	end
	db.slot = tonumber(db.slot) or DEFAULTS.slot
	ns.BuildOptions()
	Setup()
	-- (the arrow may not exist until the character frame is first shown)
	if CharacterFrame then CharacterFrame:HookScript("OnShow", Setup) end
end)

SLASH_OUTFITSPANEL1 = "/outfitspanel"
SlashCmdList["OUTFITSPANEL"] = function()
	ns.OpenOptions()
end
