local parentAddonName = "EnhanceQoL"
local addonName, addon = ...

if _G[parentAddonName] then
	addon = _G[parentAddonName]
else
	error(parentAddonName .. " is not loaded")
end

addon.Aura = addon.Aura or {}
addon.Aura.CooldownPanels = addon.Aura.CooldownPanels or {}
local CooldownPanels = addon.Aura.CooldownPanels
CooldownPanels.helper = CooldownPanels.helper or {}
local Helper = CooldownPanels.helper
local L = LibStub("AceLocale-3.0"):GetLocale("EnhanceQoL")
local LSM = LibStub("LibSharedMedia-3.0", true)
local DIRECTION_LEFT_LABEL = HUD_EDIT_MODE_SETTING_ENCOUNTER_EVENTS_ICON_DIRECTION_LEFT
local DIRECTION_RIGHT_LABEL = HUD_EDIT_MODE_SETTING_ENCOUNTER_EVENTS_ICON_DIRECTION_RIGHT
local DIRECTION_TOP_LABEL = HUD_EDIT_MODE_SETTING_ENCOUNTER_EVENTS_ICON_DIRECTION_TOP
local DIRECTION_BOTTOM_LABEL = HUD_EDIT_MODE_SETTING_ENCOUNTER_EVENTS_ICON_DIRECTION_BOTTOM

Helper.Api = Helper.Api or {}
local Api = Helper.Api

Helper.ACTIVATION_OVERLAY_COLOR_DEFAULT = Helper.ACTIVATION_OVERLAY_COLOR_DEFAULT or { 1, 0.86, 0.25, 0.55 }
Helper.CDM_AURA_OVERLAY_COLOR_DEFAULT = Helper.CDM_AURA_OVERLAY_COLOR_DEFAULT or Helper.ACTIVATION_OVERLAY_COLOR_DEFAULT

function Helper.GetSpecMenuLabel(icon, label)
	if not icon then return label end
	return "|T" .. tostring(icon) .. ":16:16|t " .. label
end

function Helper.GetClassMenuLabel(classTag, label)
	if not classTag then return label end
	local atlas = "classicon-" .. classTag:lower()
	if CreateAtlasMarkup and C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(atlas) then return CreateAtlasMarkup(atlas, 16, 16) .. " " .. label end
	local coords = CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[classTag:upper()]
	if coords then
		return string.format("|TInterface\\GLUES\\CHARACTERCREATE\\UI-CHARACTERCREATE-CLASSES:16:16:0:0:256:256:%d:%d:%d:%d|t %s", coords[1] * 256, coords[2] * 256, coords[3] * 256, coords[4] * 256, label)
	end
	return label
end

function Helper.NormalizeAuraUnit(value)
	if value == "target" or value == "pet" or value == "party" or value == "party_player" or value == "tank" or value == "healer" then return value end
	return "player"
end

function Helper.IsAuraGroupUnit(value)
	value = Helper.NormalizeAuraUnit(value)
	return value == "party" or value == "party_player" or value == "tank" or value == "healer"
end

function Helper.IsAuraRoleUnit(value)
	value = Helper.NormalizeAuraUnit(value)
	return value == "tank" or value == "healer"
end

function Helper.GetAuraUnitLabel(value)
	value = Helper.NormalizeAuraUnit(value)
	if value == "target" then return _G.TARGET or "Target" end
	if value == "pet" then return _G.PET or "Pet" end
	if value == "party" then return _G.PARTY or "Party" end
	if value == "party_player" then return L["CooldownPanelAuraUnitPartyPlayer"] or "Party + Player" end
	if value == "tank" then return _G.TANK or "Tank" end
	if value == "healer" then return _G.HEALER or "Healer" end
	return _G.PLAYER or "Player"
end

function Helper.GetAuraUnitOptions()
	return {
		{ value = "player", label = Helper.GetAuraUnitLabel("player") },
		{ value = "target", label = Helper.GetAuraUnitLabel("target") },
		{ value = "pet", label = Helper.GetAuraUnitLabel("pet") },
		{ value = "party", label = Helper.GetAuraUnitLabel("party") },
		{ value = "party_player", label = Helper.GetAuraUnitLabel("party_player") },
		{ value = "tank", label = Helper.GetAuraUnitLabel("tank") },
		{ value = "healer", label = Helper.GetAuraUnitLabel("healer") },
	}
end

Api.GetItemInfoInstantFn = C_Item and C_Item.GetItemInfoInstant
Api.GetItemIconByID = C_Item and C_Item.GetItemIconByID
Api.GetItemCooldownFn = C_Item and C_Item.GetItemCooldown
Api.GetItemSpell = C_Item and C_Item.GetItemSpell
Api.GetInventoryItemID = GetInventoryItemID
Api.GetInventoryItemCooldown = GetInventoryItemCooldown
Api.GetInventorySlotInfo = (C_PaperDollInfo and C_PaperDollInfo.GetInventorySlotInfo) or GetInventorySlotInfo
Api.GetActionInfo = GetActionInfo
Api.GetActionText = C_ActionBar and C_ActionBar.GetActionText
Api.IsAssistedCombatAction = C_ActionBar and C_ActionBar.IsAssistedCombatAction
Api.GetCursorInfo = GetCursorInfo
Api.GetCursorPosition = GetCursorPosition
Api.ClearCursor = ClearCursor
Api.DoesSpellExist = C_Spell and C_Spell.DoesSpellExist
Api.GetSpellInfoFn = GetSpellInfo
Api.GetSpellCooldownInfo = C_Spell and C_Spell.GetSpellCooldown or GetSpellCooldown
Api.GetSpellCooldownDuration = C_Spell and C_Spell.GetSpellCooldownDuration
Api.GetSpellChargesInfo = C_Spell and C_Spell.GetSpellCharges
Api.GetAuraDuration = C_UnitAuras and C_UnitAuras.GetAuraDuration
Api.GetBaseSpell = C_Spell and C_Spell.GetBaseSpell
Api.GetOverrideSpell = C_Spell and C_Spell.GetOverrideSpell
Api.IsSpellOverlayed = C_SpellActivationOverlay and C_SpellActivationOverlay.IsSpellOverlayed
Api.GetSpellPowerCost = C_Spell and C_Spell.GetSpellPowerCost
Api.EnableSpellRangeCheck = C_Spell and C_Spell.EnableSpellRangeCheck
Api.GetActiveTalentConfigID = C_ClassTalents and C_ClassTalents.GetActiveConfigID
Api.GetTraitConfigInfo = C_Traits and C_Traits.GetConfigInfo
Api.GetTraitTreeNodes = C_Traits and C_Traits.GetTreeNodes
Api.GetTraitNodeInfo = C_Traits and C_Traits.GetNodeInfo
Api.GetTraitEntryInfo = C_Traits and C_Traits.GetEntryInfo
Api.GetTraitDefinitionInfo = C_Traits and C_Traits.GetDefinitionInfo
Api.TraitNodeTypeSelection = Enum and Enum.TraitNodeType and Enum.TraitNodeType.Selection
Api.IsSpellUsableFn = C_Spell and C_Spell.IsSpellUsable or IsUsableSpell
Api.IsSpellPassiveFn = C_Spell and C_Spell.IsSpellPassive or IsPassiveSpell
Api.GetAssistedCombatNextSpell = C_AssistedCombat and C_AssistedCombat.GetNextCastSpell
Api.GetAssistedCombatRotationSpells = C_AssistedCombat and C_AssistedCombat.GetRotationSpells
Api.GetAtlasInfo = C_Texture and C_Texture.GetAtlasInfo
Api.GetFilenameFromFileDataID = C_Texture and C_Texture.GetFilenameFromFileDataID
Api.GetFileAssetID = addon.functions and addon.functions.GetFileAssetID
Api.IsKnownFileAsset = addon.functions and addon.functions.IsKnownFileAsset
Api.IsSpellKnown = function(spellId, includeOverrides)
	if not spellId then return false end
	if not C_SpellBook then return true end
	local spellBank = Enum and Enum.SpellBookSpellBank
	local playerBank = (spellBank and spellBank.Player) or 0
	local petBank = (spellBank and spellBank.Pet) or 1
	if C_SpellBook.IsSpellKnownOrInSpellBook then
		if C_SpellBook.IsSpellKnownOrInSpellBook(spellId, playerBank, includeOverrides) then return true end
		if C_SpellBook.IsSpellKnownOrInSpellBook(spellId, petBank, includeOverrides) then return true end
		return false
	end
	if not C_SpellBook.IsSpellInSpellBook then return true end
	if C_SpellBook.IsSpellInSpellBook(spellId, playerBank, includeOverrides) then return true end
	if C_SpellBook.IsSpellInSpellBook(spellId, petBank, includeOverrides) then return true end
	return false
end
Api.GetMacroInfo = GetMacroInfo
Api.GetMacroSpell = GetMacroSpell
Api.GetMacroItem = GetMacroItem
Api.GetMacroIndexByName = GetMacroIndexByName
Api.IsEquippedItem = C_Item.IsEquippedItem
Api.GetTime = GetTime
Api.MenuUtil = MenuUtil
Api.issecretvalue = _G.issecretvalue

function Helper.GetPlainPositiveSpellId(value)
	if Api.issecretvalue and Api.issecretvalue(value) then return nil end
	if type(value) ~= "number" then return nil end
	if value > 0 then return value end
	return nil
end

function Helper.GetEffectiveSpellId(spellId)
	if Api.issecretvalue and Api.issecretvalue(spellId) then return nil end
	local id = tonumber(spellId)
	if not id then return nil end
	if not Api.GetOverrideSpell then return id end
	return Helper.GetPlainPositiveSpellId(Api.GetOverrideSpell(id)) or id
end

function Helper.GetBaseSpellId(spellId)
	if Api.issecretvalue and Api.issecretvalue(spellId) then return nil end
	local id = tonumber(spellId)
	if not id then return nil end
	if not Api.GetBaseSpell then return id end
	return Helper.GetPlainPositiveSpellId(Api.GetBaseSpell(id)) or id
end
Api.DurationModifierRealTime = Enum and Enum.DurationTimeModifier and Enum.DurationTimeModifier.RealTime

function Api.GetItemCount(itemID, includeBank, includeUses, includeReagentBank, includeAccountBank)
	if not itemID then return 0 end
	if C_Item and C_Item.GetItemCount then return C_Item.GetItemCount(itemID, includeBank, includeUses, includeReagentBank, includeAccountBank) end
	return 0
end

Helper.DirectionOptions = {
	{ value = "LEFT", label = _G.HUD_EDIT_MODE_SETTING_BAGS_DIRECTION_LEFT or _G.LEFT or "Left" },
	{ value = "RIGHT", label = _G.HUD_EDIT_MODE_SETTING_BAGS_DIRECTION_RIGHT or _G.RIGHT or "Right" },
	{ value = "UP", label = _G.HUD_EDIT_MODE_SETTING_BAGS_DIRECTION_UP or _G.UP or "Up" },
	{ value = "DOWN", label = _G.HUD_EDIT_MODE_SETTING_BAGS_DIRECTION_DOWN or _G.DOWN or "Down" },
}
Helper.LayoutModeOptions = {
	{ value = "GRID", label = L["CooldownPanelLayoutModeGrid"] or "Grid" },
	{ value = "FIXED", label = L["CooldownPanelLayoutModeFixed"] or "Fixed slots" },
	{ value = "RADIAL", label = L["CooldownPanelLayoutModeRadial"] or "Radial" },
	{ value = "BAR", label = L["CooldownPanelLayoutModeBar"] },
}
function Helper.GetLayoutModeOptions()
	local hover = CooldownPanels.HoverBuffPanel
	if not (hover and hover:IsAvailable()) then return Helper.LayoutModeOptions end
	local options = { unpack(Helper.LayoutModeOptions) }
	options[#options + 1] = { value = "HOVER_BUFF", label = L["CooldownPanelHoverBuffMode"] }
	return options
end

Helper.AnchorOptions = {
	{ value = "TOPLEFT", label = L["Top Left"] or "Top Left" },
	{ value = "TOP", label = DIRECTION_TOP_LABEL },
	{ value = "TOPRIGHT", label = L["Top Right"] or "Top Right" },
	{ value = "LEFT", label = DIRECTION_LEFT_LABEL },
	{ value = "CENTER", label = L["Center"] or "Center" },
	{ value = "RIGHT", label = DIRECTION_RIGHT_LABEL },
	{ value = "BOTTOMLEFT", label = L["Bottom Left"] or "Bottom Left" },
	{ value = "BOTTOM", label = DIRECTION_BOTTOM_LABEL },
	{ value = "BOTTOMRIGHT", label = L["Bottom Right"] or "Bottom Right" },
}
Helper.GrowthPointOptions = {
	{ value = "TOPLEFT", label = DIRECTION_LEFT_LABEL },
	{ value = "TOP", label = L["Center"] or "Center" },
	{ value = "TOPRIGHT", label = DIRECTION_RIGHT_LABEL },
}
Helper.VerticalGrowthPointOptions = {
	{ value = "TOPLEFT", label = DIRECTION_TOP_LABEL },
	{ value = "TOP", label = L["Center"] or "Center" },
	{ value = "TOPRIGHT", label = DIRECTION_BOTTOM_LABEL },
}
function Helper.GetGrowthPointOptions(direction)
	direction = Helper.NormalizeDirection(direction, Helper.PANEL_LAYOUT_DEFAULTS.direction)
	if direction == "UP" or direction == "DOWN" then return Helper.VerticalGrowthPointOptions end
	return Helper.GrowthPointOptions
end
Helper.FixedGroupStartPointOptions = {
	{ value = "TOPLEFT", label = L["Top Left"] or "Top Left" },
	{ value = "TOP", label = DIRECTION_TOP_LABEL },
	{ value = "TOPRIGHT", label = L["Top Right"] or "Top Right" },
	{ value = "BOTTOMLEFT", label = L["Bottom Left"] or "Bottom Left" },
	{ value = "BOTTOM", label = DIRECTION_BOTTOM_LABEL },
	{ value = "BOTTOMRIGHT", label = L["Bottom Right"] or "Bottom Right" },
}
Helper.FontStyleOptions = addon.functions and addon.functions.GetFontStyleOptionList and addon.functions.GetFontStyleOptionList(true)
	or {
		{ value = "NONE", label = _G.NONE },
		{ value = "OUTLINE", label = L["Outline"] or "Outline" },
	}

-- need for static text hide on CD
local curveFake = C_CurveUtil:CreateCurve()
curveFake:SetType(Enum.LuaCurveType.Step)
curveFake:AddPoint(0, 0)
curveFake:AddPoint(0.5, 0)
curveFake:AddPoint(0.51, 1)
Helper.FakeCurve = curveFake

local function normalizeCDMAuraAlwaysShowMode(value, fallback)
	local mode = type(value) == "string" and string.upper(value) or nil
	if mode == "MISSING_DESATURATE" or mode == "MISSING" or mode == "SHOW" or mode == "DESATURATE" or mode == "DESATURATE_OUT_OF_COMBAT" or mode == "HIDE" then return mode end
	return fallback or "HIDE"
end

local function globalFontStyleKey()
	if addon.functions and addon.functions.GetGlobalFontStyleConfigKey then return addon.functions.GetGlobalFontStyleConfigKey() end
	return "__EQOL_GLOBAL_FONT_STYLE__"
end

local function migrateLegacyPanelFontStyleDefault(value, legacyDefault)
	local globalStyle = globalFontStyleKey()
	if value == nil or value == "" then return globalStyle end
	if addon.functions and addon.functions.NormalizeFontStyleChoice then value = addon.functions.NormalizeFontStyleChoice(value, globalStyle, true) end
	if value == legacyDefault then return globalStyle end
	return value
end

Helper.PANEL_LAYOUT_DEFAULTS = {
	panelWidthMode = "AUTO",
	panelWidth = 320,
	panelWidthSource = 0,
	panelWidthElement = "UIParent",
	iconSize = 36,
	iconSizeSeparate = false,
	iconWidth = 36,
	iconHeight = 36,
	spacing = 2,
	layoutMode = "GRID",
	barPanelWidth = 26,
	barPanelHeight = 240,
	barPanelIconSize = 18,
	barPanelOrientation = "VERTICAL",
	fixedSlotCount = 0,
	fixedGridColumns = 0,
	fixedGridRows = 0,
	direction = "RIGHT",
	wrapCount = 0,
	wrapDirection = "DOWN",
	growthPoint = "TOPLEFT",
	radialRadius = 80,
	radialRotation = 0,
	radialArcDegrees = 360,
	strata = "MEDIUM",
	rangeOverlayEnabled = false,
	rangeOverlayColor = { 1, 0.1, 0.1, 0.35 },
	procGlowEnabled = true,
	glowReady = false,
	hideGlowOutOfCombat = false,
	readyGlowStyle = "MARCHING_ANTS",
	readyGlowColor = { 1, 0.82, 0.2, 1 },
	readyGlowUseClassColor = false,
	pandemicGlowColor = { 1, 0.82, 0.2, 1 },
	readyGlowInset = 0,
	readyGlowDuration = 0,
	readyGlowCheckPower = false,
	glowPixelBorder = false,
	glowPixelCount = 8,
	glowPixelSpeed = 0.25,
	glowPixelThickness = 2,
	noDesaturation = false,
	cdmAuraAlwaysShowMode = "HIDE",
	cdmAuraMissingOnlyMyOwn = false,
	checkPower = false,
	hideWhenNoResource = false,
	powerTintColor = { 0.5, 0.5, 1, 1 },
	unusableTintColor = { 0.6, 0.6, 0.6, 1 },
	opacityOutOfCombat = 1,
	opacityInCombat = 1,
	hideInVehicle = false,
	hideInPetBattle = false,
	hideInClientScene = true,
	hideOnCooldown = false,
	showOnCooldown = false,
	showIconTexture = true,
	showCraftingQuality = false,
	craftingQualityScale = 100,
	iconShape = "DEFAULT",
	iconZoom = 0,
	iconBorderEnabled = false,
	iconBorderTexture = "DEFAULT",
	iconBorderSize = 1,
	iconBorderOffset = 0,
	iconBorderColor = { 0, 0, 0, 0.8 },
	showStacks = false,
	stackAnchor = "BOTTOMRIGHT",
	stackX = -1,
	stackY = 1,
	stackFontSize = 12,
	stackFontStyle = globalFontStyleKey(),
	stackColor = { 1, 1, 1, 1 },
	chargesAnchor = "TOP",
	chargesX = 0,
	chargesY = -1,
	chargesFontSize = 12,
	chargesFontStyle = globalFontStyleKey(),
	chargesColor = { 1, 1, 1, 1 },
	showCharges = false,
	chargesHideWhenZero = false,
	keybindsEnabled = false,
	keybindsIgnoreItems = false,
	keybindAnchor = "TOPLEFT",
	keybindX = 2,
	keybindY = -2,
	keybindFontSize = 10,
	keybindFontStyle = globalFontStyleKey(),
	cooldownDrawEdge = true,
	cooldownDrawBling = true,
	cooldownDrawSwipe = true,
	cooldownSwipeColor = { 0, 0, 0, 0.8 },
	cooldownGcdDrawEdge = false,
	cooldownGcdDrawBling = false,
	cooldownGcdDrawSwipe = false,
	showCooldownText = true,
	cdmAuraOverlayEnabled = false,
	cdmAuraOverlayColor = Helper.ACTIVATION_OVERLAY_COLOR_DEFAULT,
	activationOverlayDrawSwipe = true,
	activationOverlayDrawEdge = true,
	activationOverlayReverse = true,
	activationOverlayDesaturate = false,
	activationOverlayOnly = false,
	activationOverlayGlow = false,
	activationOverlayGlowColor = { 1, 0.82, 0.2, 1 },
	cooldownTextColor = { 1, 1, 1, 1 },
	cooldownTextStyle = globalFontStyleKey(),
	durationTextProfile = "MINIMAL",
	staticTextFont = "",
	staticTextSize = 12,
	staticTextStyle = globalFontStyleKey(),
	staticTextColor = { 1, 1, 1, 1 },
	staticTextAnchor = "CENTER",
	staticTextX = 0,
	staticTextY = 0,
	showChargesCooldown = false,
	hideChargeCooldownText = false,
	showTooltips = false,
	tooltipUseEditModePosition = false,
}

Helper.ENTRY_DEFAULTS = {
	requiredTalentSpellID = 0,
	alwaysShow = true,
	cdmAuraAlwaysShowUseGlobal = true,
	cdmAuraAlwaysShowMode = "HIDE",
	cdmAuraMissingOnlyMyOwn = false,
	hideIcon = false,
	iconSizeUseGlobal = true,
	iconSize = 36,
	iconSizeSeparate = false,
	iconWidth = 36,
	iconHeight = 36,
	iconOffsetX = 0,
	iconOffsetY = 0,
	showCooldown = true,
	showCooldownText = true,
	showCooldownTextUseGlobal = true,
	trackPassiveSpell = false,
	cooldownVisibilityUseGlobal = true,
	hideOnCooldown = false,
	showOnCooldown = false,
	showCharges = false,
	showChargesUseGlobal = true,
	showStacks = false,
	showStacksUseGlobal = true,
	stackStyleUseGlobal = true,
	stackAnchor = "BOTTOMRIGHT",
	stackX = -1,
	stackY = 1,
	stackFont = "",
	stackFontSize = 12,
	stackFontStyle = globalFontStyleKey(),
	stackColor = { 1, 1, 1, 1 },
	chargesStyleUseGlobal = true,
	chargesAnchor = "TOP",
	chargesX = 0,
	chargesY = -1,
	chargesFont = "",
	chargesFontSize = 12,
	chargesFontStyle = globalFontStyleKey(),
	chargesColor = { 1, 1, 1, 1 },
	showItemUses = false,
	showCraftingQuality = false,
	showCraftingQualityUseGlobal = true,
	showSlotDurability = false,
	showWhenEmpty = false,
	useHighestRank = false,
	showWhenNoCooldown = false,
	showWhenMissing = false,
	showIconTextureUseGlobal = true,
	cooldownVisualsUseGlobal = true,
	showChargesCooldown = false,
	hideChargeCooldownText = false,
	cooldownDrawEdge = true,
	cooldownDrawBling = true,
	cooldownDrawSwipe = true,
	cooldownSwipeColor = { 0, 0, 0, 0.8 },
	cooldownGcdDrawEdge = false,
	cooldownGcdDrawBling = false,
	cooldownGcdDrawSwipe = false,
	cdmAuraOverlayEnabled = false,
	cdmAuraOverlayEnabledUseGlobal = true,
	cdmAuraOverlayHideIcon = false,
	cdmAuraOverlayUnit = "player",
	cdmAuraOverlayTargetPlayerOnly = true,
	cdmAuraOverlayColorUseGlobal = true,
	cdmAuraOverlayReverse = true,
	cdmAuraOverlayColor = Helper.ACTIVATION_OVERLAY_COLOR_DEFAULT,
	activationOverlayBehaviorUseGlobal = true,
	activationOverlayDrawSwipe = true,
	activationOverlayDrawEdge = true,
	activationOverlayReverse = true,
	activationOverlayDesaturate = false,
	activationOverlayColor = Helper.ACTIVATION_OVERLAY_COLOR_DEFAULT,
	activationOverlayOnly = false,
	activationOverlayGlow = false,
	activationOverlayGlowColor = { 1, 0.82, 0.2, 1 },
	autoCooldownDurationEnabled = false,
	customCooldownDurationEnabled = false,
	customCooldownDuration = 0,
	customCooldownDurationTalentEnabled = false,
	customCooldownDurationTalentSpellID = 0,
	customCooldownDurationTalentDuration = 0,
	customCooldownDurationGlowThreshold = 0,
	cooldownTextUseGlobal = true,
	cooldownTextStyle = globalFontStyleKey(),
	noDesaturationUseGlobal = true,
	noDesaturation = false,
	checkPowerUseGlobal = true,
	checkPower = false,
	hideWhenNoResourceUseGlobal = true,
	hideWhenNoResource = false,
	glowReady = false,
	glowReadyUseGlobal = true,
	currentActionGlow = true,
	readyGlowCheckPower = false,
	readyGlowCheckPowerUseGlobal = true,
	interruptGlow = false,
	pandemicGlow = false,
	pandemicGlowColor = nil,
	auraDurationThresholdShowEnabled = false,
	auraDurationThresholdGlowEnabled = false,
	auraDurationThresholdAsSeconds = false,
	auraDurationThresholdMaxDuration = 30,
	auraDurationThresholdValue = 33,
	auraDurationThresholdGlowStyle = "PIXEL",
	auraDurationThresholdGlowColor = { 1, 0.2, 0.2, 1 },
	procGlowEnabled = true,
	procGlowUseGlobal = true,
	glowUseGlobal = true,
	glowUseClassColor = false,
	glowDuration = 0,
	auraAppliedSound = false,
	auraAppliedSoundFile = "None",
	auraApplicationsIncreasedSound = false,
	auraApplicationsIncreasedSoundFile = "None",
	auraRemovedSound = false,
	auraRemovedSoundFile = "None",
	soundReady = false,
	soundReadyFile = "None",
	staticText = "",
	staticTextShowOnCooldown = false,
	staticTextUseGlobal = true,
	staticTextFont = "",
	staticTextSize = 12,
	staticTextStyle = globalFontStyleKey(),
	staticTextColor = { 1, 1, 1, 1 },
	staticTextAnchor = "CENTER",
	staticTextX = 0,
	staticTextY = 0,
	stateTextureInput = "",
	stateTextureScale = 1,
	stateTextureWidth = 1,
	stateTextureHeight = 1,
	stateTextureAngle = 0,
	stateTextureDouble = false,
	stateTextureMirror = false,
	stateTextureMirrorSecond = true,
	stateTextureMirrorVertical = false,
	stateTextureMirrorVerticalSecond = false,
	stateTextureSpacingX = 0,
	stateTextureSpacingY = 0,
}

Helper.DEFAULT_PREVIEW_COUNT = 6
Helper.MAX_PREVIEW_COUNT = 200
Helper.PREVIEW_ICON = "Interface\\Icons\\INV_Misc_QuestionMark"
Helper.TOTEM_PREVIEW_ICON = 136099
Helper.PREVIEW_ICON_SIZE = 36
Helper.PREVIEW_COUNT_FONT_MIN = 12
Helper.OFFSET_RANGE = 200
Helper.SPACING_RANGE = 200
Helper.STATE_TEXTURE_SPACING_RANGE = 2000
Helper.CUSTOM_COOLDOWN_DURATION_MAX = 300
Helper.GLOW_INSET_RANGE = 100
Helper.RADIAL_RADIUS_RANGE = 600
Helper.RADIAL_ROTATION_RANGE = 360
Helper.RADIAL_ARC_DEGREES_MIN = 15
Helper.RADIAL_ARC_DEGREES_MAX = 360
Helper.EXAMPLE_COOLDOWN_PERCENT = 0.55
Helper.GLOW_STYLE_OPTIONS = {
	{ value = "BLIZZARD", labelKey = "Blizzard", fallback = "Blizzard" },
	{ value = "PROC", labelKey = "CooldownPanelGlowStyleActionButton", fallback = "Action button proc" },
	{ value = "FLASH", labelKey = "Flash", fallback = "Flash" },
	{ value = "MARCHING_ANTS", labelKey = "Marching ants", fallback = "Marching ants" },
	{ value = "PIXEL", labelKey = "Pixel", fallback = "Pixel" },
	{ value = "PULSING", labelKey = "Pulsing", fallback = "Pulsing" },
	{ value = "SOLID", labelKey = "Solid", fallback = "Solid" },
	{ value = "TINT_BORDER", labelKey = "Tint border", fallback = "Tint border" },
}
Helper.VALID_DIRECTIONS = {
	RIGHT = true,
	LEFT = true,
	UP = true,
	DOWN = true,
}
Helper.VALID_FIXED_GROUP_START_POINTS = {
	TOPLEFT = true,
	TOP = true,
	TOPRIGHT = true,
	BOTTOMLEFT = true,
	BOTTOM = true,
	BOTTOMRIGHT = true,
}
Helper.FIXED_GROUP_DYNAMIC_DIRECTIONS_BY_START_POINT = {
	TOPLEFT = { RIGHT = true, DOWN = true },
	TOP = { CENTER = true },
	TOPRIGHT = { LEFT = true, DOWN = true },
	BOTTOMLEFT = { RIGHT = true, UP = true },
	BOTTOM = { CENTER = true },
	BOTTOMRIGHT = { LEFT = true, UP = true },
}
Helper.FIXED_GROUP_DIRECTION_OPTIONS_BY_START_POINT = {}
local fixedGroupDirectionOptionByValue = {
	CENTER = { value = "CENTER", label = L["Center"] or "Center" },
}
for _, option in ipairs(Helper.DirectionOptions) do
	if option and option.value then fixedGroupDirectionOptionByValue[option.value] = option end
end
for startPoint, validDirections in pairs(Helper.FIXED_GROUP_DYNAMIC_DIRECTIONS_BY_START_POINT) do
	local options = {}
	for _, direction in ipairs({ "LEFT", "RIGHT", "UP", "DOWN", "CENTER" }) do
		local option = validDirections[direction] and fixedGroupDirectionOptionByValue[direction] or nil
		if option then options[#options + 1] = option end
	end
	Helper.FIXED_GROUP_DIRECTION_OPTIONS_BY_START_POINT[startPoint] = options
end

function Helper.NormalizeGlowStyle(style, fallback)
	local normalized = type(style) == "string" and strupper(style) or nil
	if normalized == "BLIZZARD" or normalized == "CLASSIC" or normalized == "BUTTON_GLOW" then return "BLIZZARD" end
	if normalized == "PROC" or normalized == "PROC_GLOW" or normalized == "ACTION_BUTTON_PROC" then return "PROC" end
	if normalized == "MARCHING_ANTS" or normalized == "MARCHINGANTS" or normalized == "ANTS" then return "MARCHING_ANTS" end
	if normalized == "PIXEL" or normalized == "PIXEL_GLOW" then return "PIXEL" end
	if normalized == "PULSING" or normalized == "PULSE" then return "PULSING" end
	if normalized == "SOLID" or normalized == "SOLID_BORDER" then return "SOLID" end
	if normalized == "TINT_BORDER" or normalized == "BORDER_TINT" then return "TINT_BORDER" end
	if normalized == "FLASH" then return "FLASH" end
	local normalizedFallback = type(fallback) == "string" and strupper(fallback) or nil
	if normalizedFallback == "BLIZZARD" or normalizedFallback == "CLASSIC" or normalizedFallback == "BUTTON_GLOW" then return "BLIZZARD" end
	if normalizedFallback == "PROC" or normalizedFallback == "PROC_GLOW" or normalizedFallback == "ACTION_BUTTON_PROC" then return "PROC" end
	if normalizedFallback == "FLASH" then return "FLASH" end
	if normalizedFallback == "PIXEL" or normalizedFallback == "PIXEL_GLOW" then return "PIXEL" end
	if normalizedFallback == "PULSING" or normalizedFallback == "PULSE" then return "PULSING" end
	if normalizedFallback == "SOLID" or normalizedFallback == "SOLID_BORDER" then return "SOLID" end
	if normalizedFallback == "TINT_BORDER" or normalizedFallback == "BORDER_TINT" then return "TINT_BORDER" end
	if normalizedFallback == "MARCHING_ANTS" or normalizedFallback == "MARCHINGANTS" or normalizedFallback == "ANTS" then return "MARCHING_ANTS" end
	return Helper.PANEL_LAYOUT_DEFAULTS.readyGlowStyle or "MARCHING_ANTS"
end

function Helper.NormalizeAuraThresholdGlowStyle(style, fallback)
	local normalized = Helper.NormalizeGlowStyle(style, fallback or "PIXEL")
	if normalized == "PROC" then return "PIXEL" end
	return normalized
end

function Helper.NormalizeGlowInset(value, fallback) return Helper.ClampInt(value, -Helper.GLOW_INSET_RANGE, Helper.GLOW_INSET_RANGE, fallback) end

function Helper.NormalizeIconShape(value, fallback)
	if addon.IconShape and addon.IconShape.Normalize then return addon.IconShape.Normalize(value, fallback) end
	return "DEFAULT"
end

function Helper.NormalizeGlowPixelCount(value, fallback) return Helper.ClampInt(value, 1, 32, fallback) end

function Helper.NormalizeGlowPixelSpeed(value, fallback) return Helper.ClampNumber(value, 0.05, 2, fallback) end

function Helper.NormalizeGlowPixelThickness(value, fallback) return Helper.ClampInt(value, 1, 10, fallback) end

function Helper.NormalizeTextureInput(value)
	if type(value) ~= "string" then return "" end
	if strtrim then return strtrim(value) end
	return (value:gsub("^%s+", ""):gsub("%s+$", ""))
end

function Helper.NormalizeFileDataID(value)
	local numeric = tonumber(value)
	if not numeric or numeric <= 0 then return nil end
	if math.floor(numeric) ~= numeric then return nil end
	return numeric
end

function Helper.ResolveTextureInput(value)
	local input = Helper.NormalizeTextureInput(value)
	if input == "" then return nil end

	local fileDataID = tonumber(input)
	if fileDataID and fileDataID > 0 and math.floor(fileDataID) == fileDataID then
		if Api.IsKnownFileAsset and not Api.IsKnownFileAsset(fileDataID) then return nil end
		if Api.GetFileAssetID then
			local resolvedFileID = Api.GetFileAssetID(fileDataID)
			if resolvedFileID then return "FILEID", resolvedFileID end
		elseif Api.GetFilenameFromFileDataID then
			local ok, filename = pcall(Api.GetFilenameFromFileDataID, fileDataID)
			if ok and type(filename) == "string" and filename ~= "" then return "FILEID", fileDataID, filename end
			return nil
		end
		return "FILEID", fileDataID
	end

	if Api.GetFileAssetID and (not Api.IsKnownFileAsset or Api.IsKnownFileAsset(input)) then
		local resolvedFileID = Api.GetFileAssetID(input)
		if resolvedFileID then return "FILEID", resolvedFileID end
	end

	if Api.GetAtlasInfo then
		local ok, info = pcall(Api.GetAtlasInfo, input)
		if ok and info then return "ATLAS", input, info end
	end

	return nil
end

Helper.VALID_LAYOUT_MODES = {
	HOVER_BUFF = true,
	GRID = true,
	FIXED = true,
	RADIAL = true,
	BAR = true,
}
local STRATA_ORDER = { "BACKGROUND", "LOW", "MEDIUM", "HIGH", "DIALOG", "FULLSCREEN", "FULLSCREEN_DIALOG", "TOOLTIP" }
Helper.STRATA_ORDER = STRATA_ORDER
Helper.VALID_STRATA = {}
for _, strata in ipairs(STRATA_ORDER) do
	Helper.VALID_STRATA[strata] = true
end
Helper.VALID_ANCHORS = {
	TOPLEFT = true,
	TOP = true,
	TOPRIGHT = true,
	LEFT = true,
	CENTER = true,
	RIGHT = true,
	BOTTOMLEFT = true,
	BOTTOM = true,
	BOTTOMRIGHT = true,
}
Helper.VALID_FONT_STYLE = {}
for i = 1, #Helper.FontStyleOptions do
	local option = Helper.FontStyleOptions[i]
	if option and option.value then Helper.VALID_FONT_STYLE[option.value] = true end
end
Helper.GENERIC_ANCHORS = {
	EQOL_ANCHOR_PLAYER = {
		label = L["UFPlayerFrame"] or _G.HUD_EDIT_MODE_PLAYER_FRAME_LABEL or "Player Frame",
		blizz = "PlayerFrame",
		uf = "EQOLUFPlayerFrame",
		ufKey = "player",
	},
	EQOL_ANCHOR_TARGET = {
		label = L["UFTargetFrame"] or _G.HUD_EDIT_MODE_TARGET_FRAME_LABEL or "Target Frame",
		blizz = "TargetFrame",
		uf = "EQOLUFTargetFrame",
		ufKey = "target",
	},
	EQOL_ANCHOR_TARGETTARGET = {
		label = L["UFToTFrame"] or "Target of Target",
		blizz = "TargetFrameToT",
		uf = "EQOLUFToTFrame",
		ufKey = "targettarget",
	},
	EQOL_ANCHOR_FOCUS = {
		label = L["UFFocusFrame"] or _G.HUD_EDIT_MODE_FOCUS_FRAME_LABEL or "Focus Frame",
		blizz = "FocusFrame",
		uf = "EQOLUFFocusFrame",
		ufKey = "focus",
	},
	EQOL_ANCHOR_PET = {
		label = L["UFPetFrame"] or _G.HUD_EDIT_MODE_PET_FRAME_LABEL or "Pet Frame",
		blizz = "PetFrame",
		uf = "EQOLUFPetFrame",
		ufKey = "pet",
	},
	EQOL_ANCHOR_PARTY = {
		label = _G.PARTY or L["Party"] or "Party",
		blizz = "CompactPartyFrame",
		uf = "EQOLUFPartyAnchor",
		ufKey = "party",
	},
	EQOL_ANCHOR_RAID = {
		label = _G.RAID or L["Raid"] or "Raid",
		blizz = "CompactRaidFrameContainer",
		uf = "EQOLUFRaidAnchor",
		ufKey = "raid",
	},
	EQOL_ANCHOR_BOSS = {
		label = L["UFBossFrame"] or _G.HUD_EDIT_MODE_BOSS_FRAMES_LABEL or "Boss Frame",
		blizz = "BossTargetFrameContainer",
		uf = "EQOLUFBossContainer",
		ufKey = "boss",
	},
}
Helper.GENERIC_ANCHOR_ORDER = {
	"EQOL_ANCHOR_PLAYER",
	"EQOL_ANCHOR_TARGET",
	"EQOL_ANCHOR_TARGETTARGET",
	"EQOL_ANCHOR_FOCUS",
	"EQOL_ANCHOR_PET",
	"EQOL_ANCHOR_PARTY",
	"EQOL_ANCHOR_RAID",
	"EQOL_ANCHOR_BOSS",
}
Helper.GENERIC_ANCHOR_BY_FRAME = {
	PlayerFrame = "EQOL_ANCHOR_PLAYER",
	EQOLUFPlayerFrame = "EQOL_ANCHOR_PLAYER",
	TargetFrame = "EQOL_ANCHOR_TARGET",
	EQOLUFTargetFrame = "EQOL_ANCHOR_TARGET",
	TargetFrameToT = "EQOL_ANCHOR_TARGETTARGET",
	EQOLUFToTFrame = "EQOL_ANCHOR_TARGETTARGET",
	FocusFrame = "EQOL_ANCHOR_FOCUS",
	EQOLUFFocusFrame = "EQOL_ANCHOR_FOCUS",
	PetFrame = "EQOL_ANCHOR_PET",
	EQOLUFPetFrame = "EQOL_ANCHOR_PET",
	CompactPartyFrame = "EQOL_ANCHOR_PARTY",
	EQOLUFPartyAnchor = "EQOL_ANCHOR_PARTY",
	CompactRaidFrameContainer = "EQOL_ANCHOR_RAID",
	EQOLUFRaidAnchor = "EQOL_ANCHOR_RAID",
	BossTargetFrameContainer = "EQOL_ANCHOR_BOSS",
	EQOLUFBossContainer = "EQOL_ANCHOR_BOSS",
}

function Helper.ClampNumber(value, minValue, maxValue, fallback)
	local num = tonumber(value)
	if num == nil then return fallback end
	if minValue ~= nil and num < minValue then return minValue end
	if maxValue ~= nil and num > maxValue then return maxValue end
	return num
end

-- Width links use panel identities, never frame names or mutable labels.
function Helper.CanLinkPanelWidth(panels, panelId, sourceId)
	local seen = {}
	if panelId then seen[panelId] = true end
	while sourceId and sourceId ~= 0 do
		if seen[sourceId] or not panels[sourceId] then return false end
		seen[sourceId] = true
		local layout = panels[sourceId].layout or {}
		if layout.panelWidthMode ~= "PANEL" then return true end
		sourceId = tonumber(layout.panelWidthSource)
	end
	return false
end

function Helper.ResolvePanelTargetWidth(panels, runtime, panelId, layout)
	if not layout or (layout.layoutMode and layout.layoutMode ~= "GRID") or layout.panelWidthMode == nil or layout.panelWidthMode == "AUTO" then return nil end
	local fallback = Helper.ClampNumber(layout.panelWidth, 12, 4096, 320)
	if layout.panelWidthMode == "ELEMENT" and CooldownPanels.ResolveWidthElement then
		return CooldownPanels:ResolveWidthElement(panelId, layout) or fallback
	end
	local sourceId = tonumber(layout.panelWidthSource)
	if layout.panelWidthMode == "PANEL" and sourceId and Helper.CanLinkPanelWidth(panels, panelId, sourceId) then
		local source = runtime and runtime[sourceId]
		-- This value is recorded from our own public layout calculation, not frame measurements.
		local width = source and source._eqolCalculatedPanelWidth
		if width and width > 0 then return width end
	end
	return fallback
end

function Helper.RemapPanelWidthSource(layout, panelIdMap)
	if not layout or layout.panelWidthMode ~= "PANEL" then return end
	local sourceId = panelIdMap[tonumber(layout.panelWidthSource)]
	layout.panelWidthSource = sourceId or 0
	if not sourceId then layout.panelWidthMode = "FIXED" end
end

function Helper.GetPanelWidthFitScale(targetWidth, rowWidths, rowColumns, spacing)
	if not targetWidth then return 1 end
	local scale
	for index, width in ipairs(rowWidths) do
		local gaps = math.max(0, (rowColumns[index] or 1) - 1) * spacing
		local iconWidth = width - gaps
		if iconWidth > 0 then
			local candidate = math.max(rowColumns[index] or 1, targetWidth - gaps) / iconWidth
			if not scale or candidate < scale then scale = candidate end
		end
	end
	return scale or 1
end

function Helper.ClampInt(value, minValue, maxValue, fallback)
	local num = Helper.ClampNumber(value, minValue, maxValue, fallback)
	if num == nil then return nil end
	return math.floor(num + 0.5)
end

function Helper.NormalizeAuraOverlayTextSize(value)
	-- The slider's lowest position represents the inherited cooldown text size.
	local size = Helper.ClampInt(value, 5, 64, 5)
	return size > 5 and size or nil
end

function Helper.NormalizeDirection(direction, fallback)
	if direction and Helper.VALID_DIRECTIONS[direction] then return direction end
	if fallback and Helper.VALID_DIRECTIONS[fallback] then return fallback end
	return "RIGHT"
end

function Helper.NormalizeFixedGroupStartPoint(value, fallback)
	local upperValue = type(value) == "string" and strupper(value) or nil
	if upperValue and Helper.VALID_FIXED_GROUP_START_POINTS[upperValue] then return upperValue end
	local upperFallback = type(fallback) == "string" and strupper(fallback) or nil
	if upperFallback and Helper.VALID_FIXED_GROUP_START_POINTS[upperFallback] then return upperFallback end
	return "TOPLEFT"
end

function Helper.GetDefaultFixedGroupDynamicDirection(startPoint)
	startPoint = Helper.NormalizeFixedGroupStartPoint(startPoint, "TOPLEFT")
	if startPoint == "TOP" or startPoint == "BOTTOM" then return "CENTER" end
	if startPoint == "TOPRIGHT" or startPoint == "BOTTOMRIGHT" then return "LEFT" end
	return "RIGHT"
end

function Helper.NormalizeFixedGroupDynamicDirection(startPoint, value, fallback)
	startPoint = Helper.NormalizeFixedGroupStartPoint(startPoint, "TOPLEFT")
	local validDirections = Helper.FIXED_GROUP_DYNAMIC_DIRECTIONS_BY_START_POINT[startPoint] or {}
	local upperValue = type(value) == "string" and strupper(value) or nil
	if upperValue and validDirections[upperValue] then return upperValue end
	local upperFallback = type(fallback) == "string" and strupper(fallback) or nil
	if upperFallback and validDirections[upperFallback] then return upperFallback end
	return Helper.GetDefaultFixedGroupDynamicDirection(startPoint)
end

function Helper.GetFixedGroupDynamicDirectionOptions(startPoint)
	startPoint = Helper.NormalizeFixedGroupStartPoint(startPoint, "TOPLEFT")
	return Helper.FIXED_GROUP_DIRECTION_OPTIONS_BY_START_POINT[startPoint] or {}
end

function Helper.NormalizeLayoutMode(value, fallback)
	if type(value) == "string" then
		local upper = string.upper(value)
		if Helper.VALID_LAYOUT_MODES[upper] then return upper end
	end
	if type(fallback) == "string" then
		local upper = string.upper(fallback)
		if Helper.VALID_LAYOUT_MODES[upper] then return upper end
	end
	return "GRID"
end

-- Runtime ownership stays outside SavedVariables; layout changes preserve entry modes.
Helper.barEntryPanels = setmetatable({}, { __mode = "kv" })
function Helper.BindPanelBarEntries(panel)
	for _, entry in pairs(panel.entries or {}) do
		Helper.barEntryPanels[entry] = panel
	end
end
function Helper.IsBarLayout(layout) return layout and layout.layoutMode == "BAR" or false end
function Helper.IsBarEntry(entry)
	if not entry then return false end
	local panel = Helper.barEntryPanels[entry]
	return entry.displayMode == "BAR" or (panel and Helper.IsBarLayout(panel.layout)) or false
end

-- Native aura initializers receive an immutable style view, never persisted fields.
Helper.barPanelStyleEntries = setmetatable({}, { __mode = "kv" })
Helper.barPanelStyleVersions = setmetatable({}, { __mode = "k" })
function Helper.InvalidateBarPanelStyle(layout)
	if layout then Helper.barPanelStyleVersions[layout] = (Helper.barPanelStyleVersions[layout] or 0) + 1 end
end
Helper.BAR_PANEL_STYLE_DEFAULTS = { barShowLabel = false, barIconPosition = "BOTTOM" }
function Helper.GetBarPanelStyleDefault(field, fallback, layout)
	if field == "barIconPosition" and layout and layout.barGroupsEnabled == true then return "LEFT" end
	local value = Helper.BAR_PANEL_STYLE_DEFAULTS[field]
	if value ~= nil then return value end
	return fallback
end
function Helper.IsSharedBarStyleField(field, defaults)
	if field == "showStacks" or field == "barDurationTextProfile" then return true end
	if field == "barDurationColorEnabled" or field:match("^barDurationThreshold") then return false end
	if field == "displayMode" or field == "barMode" or field == "barWidth" or field == "barHeight"
		or field == "barOrientation" or field == "barIconSize" or field == "barOffsetX" or field == "barOffsetY"
		or field == "barSpan" or field == "barStackTalentMaxEnabled" or field == "barStackTalentSpellID" or field == "barStackTalentMax" then return false end
	return defaults and defaults[field] ~= nil or false
end
function Helper.GetBarStyleScope(field)
	if field == "showStacks" or field == "barFillMode" or field == "barReverseFill" then return "Cooldown" end
	if field == "barShowIcon" or field:match("^barIcon") then return "Icon" end
	if field:match("^barBorder") then return "Border" end
	if field == "barShowLabel" or field:match("^barLabel") then return "Label" end
	if field == "barShowValueText" or field == "barDurationTextProfile" or field:match("^barValue") then return "ValueText" end
	if field == "barShowStackText" or field:match("^barStack") then return "Stacks" end
	if field:match("^barDuration") then return "DurationColors" end
	if field:match("^barCharges") or field:match("^barSegment") or field == "barShowChargeDuration" then return "Charges" end
	return "Fill"
end
function Helper.BarStyleBelongsToScope(field, scope)
	if not scope then return true end
	if field == "showStacks" and scope == "Stacks" then return true end
	if (field == "barShowValueText" or field == "barDurationTextProfile") and (scope == "Cooldown" or scope == "Charges") then return true end
	return Helper.GetBarStyleScope(field) == scope
end
function Helper.IsBarStyleOverridden(entry, field)
	if entry.barStyleUseGlobal == false then return true end
	for scope, enabled in pairs(type(entry.barStyleOverrides) == "table" and entry.barStyleOverrides or {}) do
		if enabled and Helper.BarStyleBelongsToScope(field, scope) then return true end
	end
	return false
end

-- Entry geometry inherits independently from appearance and dormant icon layouts.
function Helper.ResolveBarPanelOrientation(entry, layout)
	local orientation = entry and entry.barPanelOrientation
	if orientation == "HORIZONTAL" or orientation == "VERTICAL" then return orientation end
	return layout.barPanelOrientation == "HORIZONTAL" and "HORIZONTAL" or "VERTICAL"
end

function Helper.GetBarPanelStyleEntry(entry, layout)
	if not entry or not Helper.IsBarLayout(layout) then return entry end
	entry = rawget(entry, "_eqolBarPanelSourceEntry") or entry
	if CooldownPanels and CooldownPanels.BarGroups then layout = CooldownPanels.BarGroups.EntryLayout(entry, layout) end
	local orientation = layout._eqolBarGroupId and layout.barPanelOrientation or Helper.ResolveBarPanelOrientation(entry, layout)
	local size = Helper.ClampInt(layout.barPanelIconSize, 8, 128, 18)
	if Helper.IsBarStyleOverridden(entry, "barIconSize") then size = Helper.ClampInt(entry.barIconSize, 8, 128, size) end
	local version = Helper.barPanelStyleVersions[layout] or 0
	local usePanel = entry.barStyleUseGlobal ~= false
	local style = Helper.barPanelStyleEntries[entry]
	if not style or style._eqolBarPanelLayout ~= layout or style.barOrientation ~= orientation or style.barIconSize ~= size
		or style._eqolBarPanelStyleVersion ~= version or style._eqolBarPanelStyleGlobal ~= usePanel
		or style._eqolRawStyleVersion ~= entry._eqolBarsStaticVersion or style._eqolBarPanelStyleSource ~= layout.barStyle then
		local bars = CooldownPanels and CooldownPanels.Bars
		local defaults = bars and bars.DEFAULTS or {}
		local values = { displayMode = "BAR", barOrientation = orientation, barIconSize = size, showStacksUseGlobal = false, showCooldownTextUseGlobal = false, showCooldownText = true, _eqolBarPanelLayout = layout, _eqolBarPanelSourceEntry = entry,
			_eqolBarPanelStyleVersion = version, _eqolBarPanelStyleGlobal = usePanel, _eqolRawStyleVersion = entry._eqolBarsStaticVersion, _eqolBarPanelStyleSource = layout.barStyle }
		if usePanel then
			local shared = type(layout.barStyle) == "table" and layout.barStyle or {}
			for field, fallback in pairs(defaults) do
				if Helper.IsSharedBarStyleField(field, defaults) then
					local overridden = Helper.IsBarStyleOverridden(entry, field)
					local value
					if overridden then value = entry[field] else value = shared[field] end
					local inheritedDuration = field == "barDurationTextProfile" and value == nil
					if value == nil then value = Helper.GetBarPanelStyleDefault(field, fallback, layout) end
					if inheritedDuration then value = nil end
					if field == "barColor" and not overridden and shared[field] == nil and bars.COLORS then value = bars.COLORS[entry.barMode] or fallback end
					if type(value) == "table" then
						local copy = {}; for key, item in pairs(value) do copy[key] = item end; value = copy
					end
					values[field] = value
				end
			end
			values.showStacks = (Helper.IsBarStyleOverridden(entry, "showStacks") and entry.showStacks == true) or (not Helper.IsBarStyleOverridden(entry, "showStacks") and shared.showStacks == true)
		end
		style = setmetatable(values, { __index = function(_, field)
			if field == "_eqolBarsStaticState" then return nil end
			if usePanel and Helper.IsSharedBarStyleField(field, defaults) then return nil end
			return entry[field]
		end })
		Helper.barPanelStyleEntries[entry] = style
	end
	return style
end

-- Settings for other display modes remain stored, but are absent from bar panels.
function Helper.PrepareBarPanelSettings(settings, layout, panel)
	local hiddenGroups = {
		cooldownPanelCooldownSwipe = true, cooldownPanelCooldownText = true,
		cooldownPanelStaticText = true, cooldownPanelStacks = true,
		cooldownPanelCharges = true, cooldownPanelKeybinds = true, cooldownPanelAuraBehavior = true,
	}
	local hiddenFields = {
		iconSize = true, iconSizeSeparate = true, iconWidth = true, iconHeight = true,
		showIconTexture = true, iconShape = true, iconZoom = true,
		iconBorderEnabled = true, iconBorderTexture = true, iconBorderSize = true, iconBorderOffset = true, iconBorderColor = true,
		fixedGridColumns = true, fixedGridRows = true, fixedSlotCount = true,
		radialRadius = true, radialRotation = true, radialArcDegrees = true,
	}
	local barOnlyFields = { barPanelWidth = true, barPanelHeight = true, barPanelOrientation = true, barPanelIconSize = true, anchorMatchRelativeWidth = true, anchorMatchRelativeWidthOffset = true }
	local function hasNativeAuraEffects()
		for _, entry in pairs(panel and panel.entries or {}) do
			if entry.type == "CDM_AURA" then return true end
		end
		return false
	end
	local groupOwnedFields = { barPanelWidth = true, barPanelHeight = true, barPanelOrientation = true,
		direction = true, growthPoint = true, anchorMatchRelativeWidth = true, anchorMatchRelativeWidthOffset = true }
	local sharedIconGroup
	for _, row in ipairs(settings) do
		if row.id == "eqolCooldownPanelStandaloneBarIcon" then sharedIconGroup = row.id; break end
	end
	local strata, radial
	for index, row in ipairs(settings) do
		local field = row.field or row.navigationField
		local group = row.parentId or row.id
		if sharedIconGroup and row.parentId == "cooldownPanelIcon" and (field == "showCraftingQuality" or field == "craftingQualityScale") then
			local originalParent = row.parentId
			row._eqolRefreshBarPanelSetting = function()
				row.parentId = Helper.IsBarLayout(layout) and sharedIconGroup or originalParent
			end
		end
		if field == "strata" then strata = index end
		if field == "radialRadius" then radial = index end
		local iconOnly = row.parentId == "cooldownPanelIcon" and (field ~= "barPanelIconSize" or CooldownPanels and CooldownPanels.Bars and CooldownPanels.Bars.AppendPanelBarSettings)  and field ~= "showCraftingQuality" and field ~= "craftingQualityScale"
		local unavailable = group == "cooldownPanelAvailability" and (row.name == L["CooldownPanelRangeIndicator"]
			or row.name == L["CooldownPanelKeepIconSaturated"] or row.name == L["CooldownPanelRequireEnoughResource"])
		local hiddenForBar = hiddenGroups[group] or hiddenFields[field] or iconOnly or unavailable
			or field == "panelWidthMode" or field == "panelWidth" or field == "panelWidthSource" or field == "panelWidthElement"
			or (type(field) == "string" and field:match("^rowSize%d+$"))
		local glowGroup = type(group) == "string" and group:match("^cooldownPanelGlow")
		if hiddenForBar or barOnlyFields[field] or glowGroup or groupOwnedFields[field] then
			local shown = row.isShown
			local excluded = row.navigationSearchExcluded
			local function hidden()
				local isBar = Helper.IsBarLayout(layout)
				local grouped = CooldownPanels and CooldownPanels.BarGroups and CooldownPanels.BarGroups.Enabled(layout)
				return (isBar and (hiddenForBar or (glowGroup and not hasNativeAuraEffects()))) or (not isBar and barOnlyFields[field])
					or (grouped and groupOwnedFields[field])
			end
			row.isShown = function(...) return not hidden() and (not shown or shown(...)) end
			row._eqolRefreshBarPanelSetting = function() row.navigationSearchExcluded = hidden() or excluded end
		end
	end
	-- Strata is common to all layouts; it must not inherit the Radial divider.
	if strata and radial and strata > radial then table.insert(settings, radial, table.remove(settings, strata)) end
	Helper.RefreshBarPanelSettings(settings)
end

function Helper.RefreshBarPanelSettings(settings)
	for _, row in ipairs(settings or {}) do
		if row._eqolRefreshBarPanelSetting then row._eqolRefreshBarPanelSetting() end
	end
end

function Helper.LayoutBarPanelItems(items, layout)
	local spacing = Helper.ClampInt(layout.spacing, 0, Helper.SPACING_RANGE or 200, 2)
	local direction = Helper.NormalizeDirection(layout.direction, "DOWN")
	local wrap = Helper.ClampInt(layout.wrapCount, 0, 40, 0)
	local horizontal = direction == "LEFT" or direction == "RIGHT"
	local wrapDirection = Helper.NormalizeDirection(layout.wrapDirection, "DOWN")
	local lines, line = {}, nil
	for index, item in ipairs(items) do
		if not line or (wrap > 0 and (index - 1) % wrap == 0) then
			line = { items = {}, primary = 0, secondary = 0 }
			lines[#lines + 1] = line
		end
		local primary = horizontal and item.width or item.height
		local secondary = horizontal and item.height or item.width
		if #line.items > 0 then line.primary = line.primary + spacing end
		item._primary = line.primary
		line.primary = line.primary + primary
		line.secondary = math.max(line.secondary, secondary)
		line.items[#line.items + 1] = item
	end
	local primary, secondary = 0, 0
	for index, current in ipairs(lines) do
		if layout._eqolBarGroupId then
			current.secondary = math.max(current.secondary, Helper.ClampInt(horizontal and layout.barPanelHeight or layout.barPanelWidth, 5, 2000, horizontal and 240 or 26))
		end
		current.offset = secondary
		primary = math.max(primary, current.primary)
		secondary = secondary + current.secondary + (index < #lines and spacing or 0)
	end
	local width = math.max(1, horizontal and primary or secondary)
	local height = math.max(1, horizontal and secondary or primary)
	local point = Helper.NormalizeGrowthPoint(layout.growthPoint, "TOPLEFT")
	local offsetX = point:find("LEFT") and 0 or point:find("RIGHT") and -width or -width / 2
	local offsetY = point:find("TOP") and 0 or point:find("BOTTOM") and height or height / 2
	for _, current in ipairs(lines) do
		for _, item in ipairs(current.items) do
			local x = horizontal and item._primary or current.offset
			local y = horizontal and current.offset or item._primary
			-- Side hosts are centered; align each bar within its own flow lane.
			if layout._eqolBarGroupId then
				if horizontal then y = y + (current.secondary - item.height) / 2
				else x = x + (current.secondary - item.width) / 2 end
			end
			if direction == "LEFT" then x = primary - x - item.width end
			if direction == "UP" then y = primary - y - item.height end
			if horizontal and wrapDirection == "UP" then y = secondary - y - item.height end
			if not horizontal and wrapDirection == "LEFT" then x = secondary - x - item.width end
			item.x, item.y = offsetX + x, offsetY - y
		end
	end
	return width, height
end

function Helper.IsFixedLayout(layout) return Helper.NormalizeLayoutMode(layout and layout.layoutMode, Helper.PANEL_LAYOUT_DEFAULTS.layoutMode) == "FIXED" end

function Helper.NormalizeSlotIndex(value, fallback)
	local num = Helper.ClampInt(value, 1, 200, fallback)
	if num == nil or num < 1 then return nil end
	return num
end

function Helper.NormalizeFixedSlotCount(value, fallback)
	local num = Helper.ClampInt(value, 0, 200, fallback)
	if num == nil or num < 0 then return 0 end
	return num
end

function Helper.NormalizeSlotCoordinate(value, fallback)
	local num = Helper.ClampInt(value, 1, 200, fallback)
	if num == nil or num < 1 then return nil end
	return num
end

function Helper.NormalizeFixedGridSize(value, fallback)
	local num = Helper.ClampInt(value, 0, 40, fallback)
	if num == nil or num < 0 then return 0 end
	return num
end

function Helper.NormalizeFixedGroupMode(value, fallback)
	local mode = type(value) == "string" and string.upper(value) or nil
	if mode == "STATIC" or mode == "DYNAMIC" then return mode end
	return fallback or "DYNAMIC"
end

function Helper.GetFixedGroupMode(group)
	if type(group) ~= "table" then return "DYNAMIC" end
	return Helper.NormalizeFixedGroupMode(group.mode, "DYNAMIC")
end

local getFixedGroupStaticState
local getFixedGroupCapacityCached
local getFixedGroupDynamicTargetIndices
local setFixedGroupDynamicTargetIndices

function Helper.FixedGroupUsesStaticSlots(group)
	local cached = getFixedGroupStaticState(group)
	if cached ~= nil then return cached == true end
	return Helper.GetFixedGroupMode(group) == "STATIC"
end

function Helper.NormalizeFixedGroupIconSize(value)
	local size = Helper.ClampInt(value, 12, 128, nil)
	if size == nil then return nil end
	return size
end

function Helper.NormalizeFixedGroupIconDimension(value, fallback)
	return Helper.ClampInt(value, 12, 128, fallback)
end

function Helper.NormalizeFixedGroupLayoutOverrides(value)
	if type(value) ~= "table" then return nil end
	local normalized = {}
	if value.spacing ~= nil then normalized.spacing = Helper.ClampInt(value.spacing, 0, Helper.SPACING_RANGE or 200, Helper.PANEL_LAYOUT_DEFAULTS.spacing or 2) end
	if value.iconOffsetX ~= nil then normalized.iconOffsetX = Helper.ClampInt(value.iconOffsetX, -Helper.OFFSET_RANGE, Helper.OFFSET_RANGE, 0) end
	if value.iconOffsetY ~= nil then normalized.iconOffsetY = Helper.ClampInt(value.iconOffsetY, -Helper.OFFSET_RANGE, Helper.OFFSET_RANGE, 0) end
	if type(value.procGlowEnabled) == "boolean" then normalized.procGlowEnabled = value.procGlowEnabled == true end
	if type(value.hideGlowOutOfCombat) == "boolean" then normalized.hideGlowOutOfCombat = value.hideGlowOutOfCombat == true end
	if value.procGlowStyle ~= nil then normalized.procGlowStyle = Helper.NormalizeGlowStyle(value.procGlowStyle, Helper.PANEL_LAYOUT_DEFAULTS.readyGlowStyle) end
	if value.procGlowInset ~= nil then normalized.procGlowInset = Helper.NormalizeGlowInset(value.procGlowInset, Helper.PANEL_LAYOUT_DEFAULTS.readyGlowInset or 0) end
	if type(value.readyGlowCheckPower) == "boolean" then normalized.readyGlowCheckPower = value.readyGlowCheckPower == true end
	if value.readyGlowStyle ~= nil then normalized.readyGlowStyle = Helper.NormalizeGlowStyle(value.readyGlowStyle, Helper.PANEL_LAYOUT_DEFAULTS.readyGlowStyle) end
	if value.readyGlowInset ~= nil then normalized.readyGlowInset = Helper.NormalizeGlowInset(value.readyGlowInset, Helper.PANEL_LAYOUT_DEFAULTS.readyGlowInset or 0) end
	if type(value.readyGlowUseClassColor) == "boolean" then normalized.readyGlowUseClassColor = value.readyGlowUseClassColor end
	if value.readyGlowColor ~= nil then normalized.readyGlowColor = Helper.NormalizeColor(value.readyGlowColor, Helper.PANEL_LAYOUT_DEFAULTS.readyGlowColor) end
	if type(value.glowPixelBorder) == "boolean" then normalized.glowPixelBorder = value.glowPixelBorder == true end
	if value.glowPixelCount ~= nil then normalized.glowPixelCount = Helper.NormalizeGlowPixelCount(value.glowPixelCount, Helper.PANEL_LAYOUT_DEFAULTS.glowPixelCount or 8) end
	if value.glowPixelSpeed ~= nil then normalized.glowPixelSpeed = Helper.NormalizeGlowPixelSpeed(value.glowPixelSpeed, Helper.PANEL_LAYOUT_DEFAULTS.glowPixelSpeed or 0.25) end
	if value.glowPixelThickness ~= nil then
		normalized.glowPixelThickness = Helper.NormalizeGlowPixelThickness(value.glowPixelThickness, Helper.PANEL_LAYOUT_DEFAULTS.glowPixelThickness or 2)
	end
	if value.pandemicGlowStyle ~= nil then normalized.pandemicGlowStyle = Helper.NormalizeGlowStyle(value.pandemicGlowStyle, Helper.PANEL_LAYOUT_DEFAULTS.readyGlowStyle) end
	if value.pandemicGlowInset ~= nil then normalized.pandemicGlowInset = Helper.NormalizeGlowInset(value.pandemicGlowInset, Helper.PANEL_LAYOUT_DEFAULTS.readyGlowInset or 0) end
	if value.pandemicGlowColor ~= nil then
		normalized.pandemicGlowColor = Helper.NormalizeColor(value.pandemicGlowColor, Helper.PANEL_LAYOUT_DEFAULTS.pandemicGlowColor or Helper.PANEL_LAYOUT_DEFAULTS.readyGlowColor)
	end
	if not next(normalized) then return nil end
	return normalized
end

local function getFixedGridDefaultColumns(panel)
	if type(panel) ~= "table" then return 4 end
	local layout = type(panel.layout) == "table" and panel.layout or nil
	local configured = Helper.NormalizeFixedGridSize(layout and layout.fixedGridColumns, 0)
	if configured > 0 then return configured end
	local wrapCount = Helper.ClampInt(layout and layout.wrapCount, 0, 40, Helper.PANEL_LAYOUT_DEFAULTS.wrapCount or 0)
	if wrapCount and wrapCount > 0 then return wrapCount end
	local entryCount = type(panel.order) == "table" and #panel.order or 0
	if entryCount <= 0 then return 4 end
	if entryCount <= 4 then return entryCount end
	return math.min(math.max(math.ceil(math.sqrt(entryCount)), 4), 12)
end

local function getFixedCellKey(column, row) return tostring(column) .. ":" .. tostring(row) end

local function isWithinConfiguredFixedGrid(column, row, configuredColumns, configuredRows)
	if not (column and row) then return false end
	if configuredColumns > 0 and column > configuredColumns then return false end
	if configuredRows > 0 and row > configuredRows then return false end
	return true
end

local function claimNextFreeFixedCell(nextIndex, columns, configuredColumns, configuredRows, used)
	while true do
		local column = ((nextIndex - 1) % columns) + 1
		local row = math.floor((nextIndex - 1) / columns) + 1
		if configuredRows > 0 and row > configuredRows then return nil, nil, nextIndex end
		nextIndex = nextIndex + 1
		local key = getFixedCellKey(column, row)
		if isWithinConfiguredFixedGrid(column, row, configuredColumns, configuredRows) and not used[key] then return column, row, nextIndex end
	end
end

local function claimNextFreeFixedGroupCell(groupState, configuredColumns, configuredRows)
	local group = groupState and groupState.group or nil
	if not group then return nil end
	for groupRow = group.row, group.row + group.rows - 1 do
		for groupColumn = group.column, group.column + group.columns - 1 do
			local key = getFixedCellKey(groupColumn, groupRow)
			if isWithinConfiguredFixedGrid(groupColumn, groupRow, configuredColumns, configuredRows) and not groupState.used[key] then return groupColumn, groupRow end
		end
	end
	return nil
end

local function appendFixedGroupRange(target, firstValue, count, ascending)
	if count <= 0 then return target end
	if ascending then
		for offset = 0, count - 1 do
			target[#target + 1] = firstValue + offset
		end
	else
		for offset = count - 1, 0, -1 do
			target[#target + 1] = firstValue + offset
		end
	end
	return target
end

local fixedGroupOrderedCellsCache = setmetatable({}, { __mode = "k" })
local fixedGroupDynamicPlacementCache = setmetatable({}, { __mode = "k" })
local fixedLayoutCacheByPanel = setmetatable({}, { __mode = "k" })
local fixedGroupStaticStateByGroup = setmetatable({}, { __mode = "k" })
local fixedGroupCapacityByGroup = setmetatable({}, { __mode = "k" })
local fixedGroupDynamicTargetIndicesByGroup = setmetatable({}, { __mode = "k" })

getFixedGroupStaticState = function(group)
	if type(group) ~= "table" then return nil end
	local cached = fixedGroupStaticStateByGroup[group]
	if cached ~= nil then return cached == true end
	return nil
end

getFixedGroupCapacityCached = function(group)
	if type(group) ~= "table" then return 0 end
	local cached = fixedGroupCapacityByGroup[group]
	if type(cached) == "number" then return cached end
	local columns = Helper.NormalizeFixedGridSize(group.columns, 0)
	local rows = Helper.NormalizeFixedGridSize(group.rows, 0)
	if columns <= 0 or rows <= 0 then return 0 end
	local capacity = columns * rows
	fixedGroupCapacityByGroup[group] = capacity
	return capacity
end

getFixedGroupDynamicTargetIndices = function(group)
	if type(group) ~= "table" then return nil end
	local cached = fixedGroupDynamicTargetIndicesByGroup[group]
	if type(cached) == "table" then return cached end
	return nil
end

setFixedGroupDynamicTargetIndices = function(group, targetIndices)
	if type(group) ~= "table" then return end
	if type(targetIndices) == "table" then
		fixedGroupDynamicTargetIndicesByGroup[group] = targetIndices
	else
		fixedGroupDynamicTargetIndicesByGroup[group] = nil
	end
end

local function getFixedGroupPlacementSignature(columns, rows, originColumn, originRow, startPoint, direction)
	return table.concat({
		tostring(columns),
		tostring(rows),
		tostring(originColumn),
		tostring(originRow),
		tostring(startPoint),
		tostring(direction),
	}, ":")
end

function Helper.GetFixedGroupOrderedCells(group)
	local cells = {}
	if type(group) ~= "table" then return cells end
	local columns = Helper.NormalizeFixedGridSize(group.columns, 0)
	local rows = Helper.NormalizeFixedGridSize(group.rows, 0)
	local originColumn = Helper.NormalizeSlotCoordinate(group.column)
	local originRow = Helper.NormalizeSlotCoordinate(group.row)
	if not (originColumn and originRow) or columns <= 0 or rows <= 0 then return cells end

	local startPoint = Helper.NormalizeFixedGroupStartPoint(group.dynamicStartPoint, "TOPLEFT")
	local direction = Helper.NormalizeFixedGroupDynamicDirection(startPoint, group.dynamicDirection, nil)
	local signature = getFixedGroupPlacementSignature(columns, rows, originColumn, originRow, startPoint, direction)
	local cached = fixedGroupOrderedCellsCache[group]
	if cached and cached.signature == signature and type(cached.cells) == "table" then return cached.cells end
	local centerGrowth = direction == "CENTER"
	local horizontalFirst = centerGrowth or direction == "RIGHT" or direction == "LEFT"
	local topToBottom = centerGrowth and startPoint ~= "BOTTOM" or direction == "DOWN" or (horizontalFirst and (startPoint == "TOPLEFT" or startPoint == "TOPRIGHT"))
	local leftToRight = direction == "RIGHT" or ((not horizontalFirst) and (startPoint == "TOPLEFT" or startPoint == "BOTTOMLEFT"))
	local orderedColumns = centerGrowth and appendFixedGroupRange({}, originColumn, columns, true) or appendFixedGroupRange({}, originColumn, columns, leftToRight)
	local orderedRows = appendFixedGroupRange({}, originRow, rows, topToBottom)

	if horizontalFirst then
		for rowIndex = 1, #orderedRows do
			local row = orderedRows[rowIndex]
			for columnIndex = 1, #orderedColumns do
				cells[#cells + 1] = {
					column = orderedColumns[columnIndex],
					row = row,
				}
			end
		end
	else
		for columnIndex = 1, #orderedColumns do
			local column = orderedColumns[columnIndex]
			for rowIndex = 1, #orderedRows do
				cells[#cells + 1] = {
					column = column,
					row = orderedRows[rowIndex],
				}
			end
		end
	end

	fixedGroupOrderedCellsCache[group] = {
		signature = signature,
		cells = cells,
	}
	return cells
end

function Helper.IsFixedGroupCenterGrowth(group)
	if type(group) ~= "table" or Helper.FixedGroupUsesStaticSlots(group) == true then return false end
	local startPoint = Helper.NormalizeFixedGroupStartPoint(group.dynamicStartPoint, "TOPLEFT")
	local direction = Helper.NormalizeFixedGroupDynamicDirection(startPoint, group.dynamicDirection, nil)
	return direction == "CENTER" and (startPoint == "TOP" or startPoint == "BOTTOM")
end

function Helper.GetFixedGroupDynamicPlacement(group, localIndex, itemCount)
	if type(group) ~= "table" then return nil end
	local columns = Helper.NormalizeFixedGridSize(group.columns, 0)
	local rows = Helper.NormalizeFixedGridSize(group.rows, 0)
	local originColumn = Helper.NormalizeSlotCoordinate(group.column)
	local originRow = Helper.NormalizeSlotCoordinate(group.row)
	if not (originColumn and originRow) or columns <= 0 or rows <= 0 then return nil end

	local count = math.floor(tonumber(itemCount) or 0)
	local index = math.floor(tonumber(localIndex) or 0)
	local capacity = columns * rows
	if count < 1 or index < 1 then return nil end
	if count > capacity then count = capacity end
	if index > count then return nil end

	local startPoint = Helper.NormalizeFixedGroupStartPoint(group.dynamicStartPoint, "TOPLEFT")
	local direction = Helper.NormalizeFixedGroupDynamicDirection(startPoint, group.dynamicDirection, nil)
	local signature = getFixedGroupPlacementSignature(columns, rows, originColumn, originRow, startPoint, direction)
	local dynamicCache = fixedGroupDynamicPlacementCache[group]
	if not dynamicCache or dynamicCache.signature ~= signature then
		dynamicCache = {
			signature = signature,
			counts = {},
		}
		fixedGroupDynamicPlacementCache[group] = dynamicCache
	end
	local countCache = dynamicCache.counts[count]
	if type(countCache) ~= "table" then
		countCache = {}
		dynamicCache.counts[count] = countCache
	end
	local cached = countCache[index]
	if cached ~= nil then
		if cached == false then return nil end
		return cached
	end
	if direction == "CENTER" and (startPoint == "TOP" or startPoint == "BOTTOM") then
		local zeroIndex = index - 1
		local rowIndex = math.floor(zeroIndex / columns)
		if rowIndex >= rows then return nil end
		local rowCount = math.min(columns, count - (rowIndex * columns))
		if rowCount <= 0 then return nil end
		local columnIndex = zeroIndex % columns
		local startOffset = (columns - rowCount) / 2
		local baseStart = math.floor(startOffset)
		local fractionalStart = startOffset - baseStart
		local row = startPoint == "BOTTOM" and (originRow + rows - 1 - rowIndex) or (originRow + rowIndex)
		local placement = {
			column = originColumn + baseStart + columnIndex,
			row = row,
			offsetSlotsX = fractionalStart,
			offsetSlotsY = 0,
			rowCount = rowCount,
			rowIndex = rowIndex,
			columnIndex = columnIndex,
			count = count,
			index = index,
		}
		countCache[index] = placement
		return placement
	end

	local orderedCells = Helper.GetFixedGroupOrderedCells(group)
	local cell = orderedCells[index]
	if not cell then
		countCache[index] = false
		return nil
	end
	local placement = {
		column = cell.column,
		row = cell.row,
		offsetSlotsX = 0,
		offsetSlotsY = 0,
		count = count,
		index = index,
	}
	countCache[index] = placement
	return placement
end

function Helper.NormalizeFixedGroupId(value)
	if type(value) == "number" then value = tostring(math.floor(value)) end
	if type(value) ~= "string" then return nil end
	if strtrim then
		value = strtrim(value)
	else
		value = value:match("^%s*(.-)%s*$")
	end
	if value == "" then return nil end
	return value
end

function Helper.NormalizeFixedGroups(layout)
	if type(layout) ~= "table" then return {} end
	local source = layout.fixedGroups
	if type(source) ~= "table" then
		source = {}
		layout.fixedGroups = source
		return source
	end
	local seen = {}
	local fallbackIndex = 1
	local writeIndex = 1
	for i = 1, #source do
		local group = source[i]
		if type(group) == "table" then
			local id = Helper.NormalizeFixedGroupId(group.id)
			if not id then id = "group" .. tostring(fallbackIndex) end
			while seen[id] do
				fallbackIndex = fallbackIndex + 1
				id = "group" .. tostring(fallbackIndex)
			end
			local column = Helper.NormalizeSlotCoordinate(group.column)
			local row = Helper.NormalizeSlotCoordinate(group.row)
			local columns = Helper.NormalizeFixedGridSize(group.columns, 0)
			local rows = Helper.NormalizeFixedGridSize(group.rows, 0)
			if column and row and columns > 0 and rows > 0 then
				local name = type(group.name) == "string" and group.name or ""
				if strtrim then
					name = strtrim(name)
				else
					name = name:match("^%s*(.-)%s*$")
				end
				if name == "" then name = "Group " .. tostring(fallbackIndex) end
				if writeIndex ~= i then
					source[writeIndex] = group
					source[i] = nil
				end
				group.id = id
				group.name = name
				group.column = column
				group.row = row
				group.columns = columns
				group.rows = rows
				group.mode = Helper.NormalizeFixedGroupMode(group.mode, "DYNAMIC")
				fixedGroupStaticStateByGroup[group] = group.mode == "STATIC"
				fixedGroupCapacityByGroup[group] = columns * rows
				group.dynamicStartPoint = Helper.NormalizeFixedGroupStartPoint(group.dynamicStartPoint, "TOPLEFT")
				group.dynamicDirection = Helper.NormalizeFixedGroupDynamicDirection(group.dynamicStartPoint, group.dynamicDirection, nil)
				group.iconSize = Helper.NormalizeFixedGroupIconSize(group.iconSize)
				group.iconSizeSeparate = group.iconSizeSeparate == true
				if group.iconSizeSeparate or group.iconWidth ~= nil then group.iconWidth = Helper.NormalizeFixedGroupIconDimension(group.iconWidth, group.iconSize or Helper.PANEL_LAYOUT_DEFAULTS.iconWidth or 36) end
				if group.iconSizeSeparate or group.iconHeight ~= nil then group.iconHeight = Helper.NormalizeFixedGroupIconDimension(group.iconHeight, group.iconSize or Helper.PANEL_LAYOUT_DEFAULTS.iconHeight or 36) end
				group.layoutOverrides = Helper.NormalizeFixedGroupLayoutOverrides(group.layoutOverrides)
				seen[id] = true
				writeIndex = writeIndex + 1
			end
			fallbackIndex = fallbackIndex + 1
		end
	end
	for i = writeIndex, #source do
		source[i] = nil
	end
	layout.fixedGroups = source
	return source
end

function Helper.InvalidateFixedLayoutCache(panel)
	if type(panel) ~= "table" then return end
	fixedLayoutCacheByPanel[panel] = nil
end

function Helper.GetFixedGroupById(panelOrLayout, groupId)
	groupId = Helper.NormalizeFixedGroupId(groupId)
	if not groupId then return nil end
	if type(panelOrLayout) == "table" and type(panelOrLayout.entries) == "table" and type(panelOrLayout.order) == "table" then
		local cache = Helper.GetFixedLayoutCache and Helper.GetFixedLayoutCache(panelOrLayout) or nil
		local group = cache and cache.groupById and cache.groupById[groupId] or nil
		if group then return group, cache and cache.groupIndexById and cache.groupIndexById[groupId] or nil end
	end
	local layout = panelOrLayout
	if type(panelOrLayout) == "table" and type(panelOrLayout.layout) == "table" then layout = panelOrLayout.layout end
	local groups = Helper.NormalizeFixedGroups(layout)
	for i = 1, #groups do
		local group = groups[i]
		if group and group.id == groupId then return group, i end
	end
	return nil
end

function Helper.GetFixedGroupCapacity(group)
	if type(group) ~= "table" then return 0 end
	return getFixedGroupCapacityCached(group)
end

function Helper.GetFixedGroupDynamicTargetIndices(group)
	return getFixedGroupDynamicTargetIndices(group)
end

function Helper.GetFixedGridCapacity(panel)
	if type(panel) ~= "table" then return 0 end
	local layout = type(panel.layout) == "table" and panel.layout or nil
	local columns = Helper.NormalizeFixedGridSize(layout and layout.fixedGridColumns, 0)
	local rows = Helper.NormalizeFixedGridSize(layout and layout.fixedGridRows, 0)
	if columns <= 0 or rows <= 0 then return 0 end
	return columns * rows
end

function Helper.GetFixedGroupAtCell(panelOrLayout, column, row, ignoreGroupId)
	column = Helper.NormalizeSlotCoordinate(column)
	row = Helper.NormalizeSlotCoordinate(row)
	ignoreGroupId = Helper.NormalizeFixedGroupId(ignoreGroupId)
	if not (column and row) then return nil end
	if type(panelOrLayout) == "table" and type(panelOrLayout.entries) == "table" and type(panelOrLayout.order) == "table" and ignoreGroupId == nil then
		local cache = Helper.GetFixedLayoutCache and Helper.GetFixedLayoutCache(panelOrLayout) or nil
		local group = cache and cache.groupAtCell and cache.groupAtCell[getFixedCellKey(column, row)] or nil
		if group then
			local groupId = group and group.id or nil
			return group, groupId and cache and cache.groupIndexById and cache.groupIndexById[groupId] or nil
		end
	end
	local layout = panelOrLayout
	if type(panelOrLayout) == "table" and type(panelOrLayout.layout) == "table" then layout = panelOrLayout.layout end
	local groups = Helper.NormalizeFixedGroups(layout)
	for i = 1, #groups do
		local group = groups[i]
		if group and group.id ~= ignoreGroupId then
			local right = group.column + group.columns - 1
			local bottom = group.row + group.rows - 1
			if column >= group.column and column <= right and row >= group.row and row <= bottom then return group, i end
		end
	end
	return nil
end

function Helper.GetFixedGroupLocalIndex(group, column, row)
	if type(group) ~= "table" then return nil end
	column = Helper.NormalizeSlotCoordinate(column)
	row = Helper.NormalizeSlotCoordinate(row)
	if not (column and row) then return nil end
	if Helper.FixedGroupUsesStaticSlots(group) ~= true then
		local orderedCells = Helper.GetFixedGroupOrderedCells(group)
		for index = 1, #orderedCells do
			local cell = orderedCells[index]
			if cell and cell.column == column and cell.row == row then return index end
		end
		return nil
	end
	local relativeColumn = column - group.column + 1
	local relativeRow = row - group.row + 1
	if relativeColumn < 1 or relativeRow < 1 or relativeColumn > group.columns or relativeRow > group.rows then return nil end
	return ((relativeRow - 1) * group.columns) + relativeColumn
end

function Helper.SyncEntryFixedGroupIconState(panelOrLayout, entry, resolvedGroup)
	if type(entry) ~= "table" then return nil end
	local group = type(resolvedGroup) == "table" and resolvedGroup or Helper.GetFixedGroupById(panelOrLayout, entry.fixedGroupId)
	local groupIconSize = group and Helper.NormalizeFixedGroupIconSize(group.iconSize) or nil
	local groupIconSizeSeparate = group and group.iconSizeSeparate == true
	if group and (groupIconSize ~= nil or groupIconSizeSeparate) then
		if entry.fixedGroupIconSizeInherited ~= true then
			entry.fixedGroupIconSizePrevUseGlobal = entry.iconSizeUseGlobal
			entry.fixedGroupIconSizePrev = entry.iconSize
			entry.fixedGroupIconSizePrevSeparate = entry.iconSizeSeparate
			entry.fixedGroupIconSizePrevWidth = entry.iconWidth
			entry.fixedGroupIconSizePrevHeight = entry.iconHeight
		end
		entry.iconSizeUseGlobal = false
		entry.iconSizeSeparate = groupIconSizeSeparate
		entry.iconSize = groupIconSize or entry.iconSize
		if groupIconSizeSeparate then
			entry.iconWidth = Helper.NormalizeFixedGroupIconDimension(group.iconWidth, entry.iconSize or Helper.ENTRY_DEFAULTS.iconSize)
			entry.iconHeight = Helper.NormalizeFixedGroupIconDimension(group.iconHeight, entry.iconSize or Helper.ENTRY_DEFAULTS.iconSize)
		end
		entry.fixedGroupIconSizeInherited = true
	elseif entry.fixedGroupIconSizeInherited == true then
		local previousUseGlobal = entry.fixedGroupIconSizePrevUseGlobal
		if type(previousUseGlobal) == "boolean" then
			entry.iconSizeUseGlobal = previousUseGlobal
		else
			entry.iconSizeUseGlobal = true
		end
		entry.iconSize = entry.fixedGroupIconSizePrev
		entry.iconSizeSeparate = entry.fixedGroupIconSizePrevSeparate
		entry.iconWidth = entry.fixedGroupIconSizePrevWidth
		entry.iconHeight = entry.fixedGroupIconSizePrevHeight
		entry.fixedGroupIconSizeInherited = nil
		entry.fixedGroupIconSizePrevUseGlobal = nil
		entry.fixedGroupIconSizePrev = nil
		entry.fixedGroupIconSizePrevSeparate = nil
		entry.fixedGroupIconSizePrevWidth = nil
		entry.fixedGroupIconSizePrevHeight = nil
	else
		entry.fixedGroupIconSizeInherited = nil
		entry.fixedGroupIconSizePrevUseGlobal = nil
		entry.fixedGroupIconSizePrev = nil
		entry.fixedGroupIconSizePrevSeparate = nil
		entry.fixedGroupIconSizePrevWidth = nil
		entry.fixedGroupIconSizePrevHeight = nil
	end
	return group
end

function Helper.GetFixedLayoutCache(panel)
	if type(panel) ~= "table" or type(panel.entries) ~= "table" or type(panel.order) ~= "table" then return nil end
	panel.layout = type(panel.layout) == "table" and panel.layout or {}
	local layout = panel.layout
	local cache = fixedLayoutCacheByPanel[panel]
	local groupsRef = type(layout.fixedGroups) == "table" and layout.fixedGroups or nil
	if
		cache
		and cache.layoutRef == layout
		and cache.groupsRef == groupsRef
		and cache.entriesRef == panel.entries
		and cache.orderRef == panel.order
		and cache.orderCount == #panel.order
		and cache.groupCount == (groupsRef and #groupsRef or 0)
		and cache.fixedGridColumns == layout.fixedGridColumns
		and cache.fixedGridRows == layout.fixedGridRows
		and cache.wrapCount == layout.wrapCount
		and cache.dynamicTargetsReady ~= false
	then
		return cache
	end

	local fixedGroups = Helper.NormalizeFixedGroups(layout)
	local fixedGroupById = {}
	local fixedGroupIndexById = {}
	local fixedGroupAtCell = {}
	local groupEntryIds = {}
	local dynamicGroupEntries = {}
	local entryAtUngroupedCell = {}
	local entryAtStaticGroupCell = {}
	local placedEntries = {}
	local configuredColumns = Helper.NormalizeFixedGridSize(layout.fixedGridColumns, 0)
	local configuredRows = Helper.NormalizeFixedGridSize(layout.fixedGridRows, 0)
	local used = {}
	local groupStates = {}
	local columns = getFixedGridDefaultColumns(panel)
	local nextIndex = 1
	local maxColumn = 0
	local maxRow = 0

	for i = 1, #fixedGroups do
		local group = fixedGroups[i]
		if group then
			local right = group.column + group.columns - 1
			local bottom = group.row + group.rows - 1
			fixedGroupById[group.id] = group
			fixedGroupIndexById[group.id] = i
			groupEntryIds[group.id] = {}
			entryAtStaticGroupCell[group.id] = {}
			if right > columns then columns = right end
			if right > maxColumn then maxColumn = right end
			if bottom > maxRow then maxRow = bottom end
			groupStates[group.id] = {
				group = group,
				used = {},
			}
			for groupRow = group.row, bottom do
				for groupColumn = group.column, right do
					local key = getFixedCellKey(groupColumn, groupRow)
					fixedGroupAtCell[key] = group
					used[key] = true
				end
			end
		end
	end

	for _, entryId in ipairs(panel.order) do
		local entry = panel.entries[entryId]
		if entry then
			local groupId = Helper.NormalizeFixedGroupId(entry.fixedGroupId)
			local group = groupId and fixedGroupById[groupId] or nil
			if group then
				entry.fixedGroupId = group.id
				Helper.SyncEntryFixedGroupIconState(layout, entry, group)
				groupEntryIds[group.id][#groupEntryIds[group.id] + 1] = entryId
				if Helper.FixedGroupUsesStaticSlots(group) then
					local groupState = groupStates[group.id]
					local column = Helper.NormalizeSlotCoordinate(entry.slotColumn)
					local row = Helper.NormalizeSlotCoordinate(entry.slotRow)
					local key = (column and row) and getFixedCellKey(column, row) or nil
					local withinGroup = key ~= nil
						and column >= group.column
						and column <= (group.column + group.columns - 1)
						and row >= group.row
						and row <= (group.row + group.rows - 1)
						and isWithinConfiguredFixedGrid(column, row, configuredColumns, configuredRows)
						and not groupState.used[key]
					if not withinGroup then
						column = nil
						row = nil
						key = nil
					end
					if not (column and row) then
						column, row = claimNextFreeFixedGroupCell(groupState, configuredColumns, configuredRows)
						key = (column and row) and getFixedCellKey(column, row) or nil
					end
					if key then
						groupState.used[key] = true
						entry.slotColumn = column
						entry.slotRow = row
						entry.slotIndex = nil
						entryAtStaticGroupCell[group.id][key] = entryId
						placedEntries[#placedEntries + 1] = {
							entryId = entryId,
							column = column,
							row = row,
						}
					else
						entry.slotColumn = nil
						entry.slotRow = nil
						entry.slotIndex = nil
					end
				else
					entry.slotIndex = nil
					local dynamicEntries = dynamicGroupEntries[group.id]
					if not dynamicEntries then
						dynamicEntries = {}
						dynamicGroupEntries[group.id] = dynamicEntries
					end
					dynamicEntries[#dynamicEntries + 1] = entryId
				end
			else
				entry.fixedGroupId = nil
				Helper.SyncEntryFixedGroupIconState(layout, entry, nil)
				local column = Helper.NormalizeSlotCoordinate(entry.slotColumn)
				local row = Helper.NormalizeSlotCoordinate(entry.slotRow)
				local key = (column and row) and getFixedCellKey(column, row) or nil
				if key and (used[key] or not isWithinConfiguredFixedGrid(column, row, configuredColumns, configuredRows)) then
					column = nil
					row = nil
					key = nil
				end
				if not (column and row) then
					local slot = Helper.NormalizeSlotIndex(entry.slotIndex)
					if slot then
						local derivedColumn = ((slot - 1) % columns) + 1
						local derivedRow = math.floor((slot - 1) / columns) + 1
						local derivedKey = getFixedCellKey(derivedColumn, derivedRow)
						if isWithinConfiguredFixedGrid(derivedColumn, derivedRow, configuredColumns, configuredRows) and not used[derivedKey] then
							column = derivedColumn
							row = derivedRow
							key = derivedKey
						end
					end
				end
				if not (column and row) then
					column, row, nextIndex = claimNextFreeFixedCell(nextIndex, columns, configuredColumns, configuredRows, used)
					key = (column and row) and getFixedCellKey(column, row) or nil
				end
				if key then
					used[key] = true
					entry.slotColumn = column
					entry.slotRow = row
					entry.slotIndex = ((row - 1) * columns) + column
					entryAtUngroupedCell[key] = entryId
					placedEntries[#placedEntries + 1] = {
						entryId = entryId,
						column = column,
						row = row,
					}
					if entry.slotColumn > maxColumn then maxColumn = entry.slotColumn end
					if entry.slotRow > maxRow then maxRow = entry.slotRow end
					if entry.slotIndex >= nextIndex then nextIndex = entry.slotIndex + 1 end
				else
					entry.slotColumn = nil
					entry.slotRow = nil
					entry.slotIndex = nil
				end
			end
		end
	end

	local boundsColumns = configuredColumns > 0 and configuredColumns or maxColumn
	local boundsRows = configuredRows > 0 and configuredRows or maxRow
	local slotCount = 0
	local slotEntryIds = {}
	local staticTargetIndexByEntryId = {}
	local dynamicTargetsReady = true
	if not (boundsColumns <= 0 and boundsRows <= 0) then
		if boundsColumns <= 0 then boundsColumns = 1 end
		if boundsRows <= 0 then boundsRows = 1 end
		slotCount = boundsColumns * boundsRows
		for i = 1, #fixedGroups do
			local group = fixedGroups[i]
			if group and not Helper.FixedGroupUsesStaticSlots(group) then
				local list = dynamicGroupEntries[group.id] or nil
				local capacity = Helper.GetFixedGroupCapacity(group)
				local dynamicCount = list and #list or 0
				local targetCount = Helper.IsFixedGroupCenterGrowth(group) and dynamicCount or capacity
				local targetIndices = getFixedGroupDynamicTargetIndices(group) or {}
				for groupIndex = 1, targetCount do
					local placement = Helper.GetFixedGroupDynamicPlacement(group, groupIndex, targetCount)
					local column = placement and placement.column or nil
					local row = placement and placement.row or nil
					if column and row and column <= boundsColumns and row <= boundsRows then
						targetIndices[groupIndex] = ((row - 1) * boundsColumns) + column
					else
						targetIndices[groupIndex] = nil
					end
				end
				for groupIndex = targetCount + 1, #targetIndices do
					targetIndices[groupIndex] = nil
				end
				setFixedGroupDynamicTargetIndices(group, targetIndices)
			elseif group then
				setFixedGroupDynamicTargetIndices(group, nil)
			end
		end
		for i = 1, #placedEntries do
			local placed = placedEntries[i]
			local column = placed.column
			local row = placed.row
			if column and row and column <= boundsColumns and row <= boundsRows then
				local targetIndex = ((row - 1) * boundsColumns) + column
				slotEntryIds[targetIndex] = placed.entryId
				staticTargetIndexByEntryId[placed.entryId] = targetIndex
			end
		end
		for i = 1, #fixedGroups do
			local group = fixedGroups[i]
			local list = group and not Helper.FixedGroupUsesStaticSlots(group) and dynamicGroupEntries[group.id] or nil
			if list then
				local targetIndices = getFixedGroupDynamicTargetIndices(group)
				local limit = math.min(targetIndices and #targetIndices or 0, #list)
				for groupIndex = 1, limit do
					local targetIndex = targetIndices[groupIndex]
					if targetIndex then slotEntryIds[targetIndex] = list[groupIndex] end
				end
			end
		end
	else
		for i = 1, #fixedGroups do
			local group = fixedGroups[i]
			if group and Helper.FixedGroupUsesStaticSlots(group) ~= true then
				dynamicTargetsReady = false
				break
			end
		end
	end

	cache = {
		layoutRef = layout,
		groupsRef = layout.fixedGroups,
		entriesRef = panel.entries,
		orderRef = panel.order,
		orderCount = #panel.order,
		groupCount = #fixedGroups,
		fixedGridColumns = layout.fixedGridColumns,
		fixedGridRows = layout.fixedGridRows,
		wrapCount = layout.wrapCount,
		dynamicTargetsReady = dynamicTargetsReady,
		groups = fixedGroups,
		groupById = fixedGroupById,
		groupIndexById = fixedGroupIndexById,
		groupAtCell = fixedGroupAtCell,
		groupEntryIds = groupEntryIds,
		dynamicGroupEntries = dynamicGroupEntries,
		entryAtUngroupedCell = entryAtUngroupedCell,
		entryAtStaticGroupCell = entryAtStaticGroupCell,
		placedEntries = placedEntries,
		maxColumn = maxColumn,
		maxRow = maxRow,
		boundsColumns = boundsColumns,
		boundsRows = boundsRows,
		slotCount = slotCount,
		slotEntryIds = slotEntryIds,
		staticTargetIndexByEntryId = staticTargetIndexByEntryId,
	}
	fixedLayoutCacheByPanel[panel] = cache
	return cache
end

function Helper.EnsureFixedSlotAssignments(panel)
	local cache = Helper.GetFixedLayoutCache(panel)
	if not cache then return 0, 0 end
	return cache.maxColumn or 0, cache.maxRow or 0
end

function Helper.GetAssignedFixedSlotCount(panel)
	if type(panel) ~= "table" then return 0 end
	local cache = Helper.GetFixedLayoutCache(panel)
	if not cache then return 0 end
	local maxColumn = cache.maxColumn or 0
	local maxRow = cache.maxRow or 0
	local columns = Helper.NormalizeFixedGridSize(panel.layout and panel.layout.fixedGridColumns, 0)
	if columns <= 0 then columns = math.max(maxColumn, 1) end
	if maxRow <= 0 then return 0 end
	return maxRow * columns
end

function Helper.GetFixedGridBounds(panel, includePreviewPadding)
	if type(panel) ~= "table" then return 0, 0 end
	local cache = Helper.GetFixedLayoutCache(panel)
	local columns = cache and cache.boundsColumns or 0
	local rows = cache and cache.boundsRows or 0
	if columns <= 0 and rows <= 0 then return 0, 0 end
	if columns <= 0 then columns = 1 end
	if rows <= 0 then rows = 1 end
	if includePreviewPadding then
		local paddedColumns = columns + 1
		local paddedRows = rows + 1
		if paddedColumns * paddedRows <= (Helper.MAX_PREVIEW_COUNT or 200) then
			columns = paddedColumns
			rows = paddedRows
		elseif columns * paddedRows <= (Helper.MAX_PREVIEW_COUNT or 200) then
			rows = paddedRows
		elseif paddedColumns * rows <= (Helper.MAX_PREVIEW_COUNT or 200) then
			columns = paddedColumns
		end
	end
	return columns, rows
end

function Helper.GetFixedSlotCount(panel, includeDefaultPreview)
	if type(panel) ~= "table" then
		if includeDefaultPreview then return Helper.DEFAULT_PREVIEW_COUNT end
		return 0
	end
	local columns, rows = Helper.GetFixedGridBounds(panel, false)
	local count = columns * rows
	if count <= 0 and includeDefaultPreview then return Helper.DEFAULT_PREVIEW_COUNT end
	return count
end

function Helper.BuildFixedSlotEntryIds(panel, filterFn, includePreviewPadding)
	if type(panel) ~= "table" or type(panel.entries) ~= "table" or type(panel.order) ~= "table" then return nil, 0, 0, 0 end
	local previewPadding = includePreviewPadding == true
	local cache = Helper.GetFixedLayoutCache(panel)
	if type(filterFn) ~= "function" and not previewPadding and cache then return cache.slotEntryIds or {}, cache.slotCount or 0, cache.boundsColumns or 0, cache.boundsRows or 0 end
	local columns = cache and cache.boundsColumns or 0
	local rows = cache and cache.boundsRows or 0
	if previewPadding or not cache then
		columns, rows = Helper.GetFixedGridBounds(panel, previewPadding)
	end
	local count = columns * rows
	if count <= 0 then return {}, 0, columns, rows end
	local slotEntryIds = {}
	local groups = cache and cache.groups or Helper.NormalizeFixedGroups(panel.layout)
	local groupById = cache and cache.groupById or nil
	local dynamicGroupEntries = {}
	if type(filterFn) ~= "function" and cache and cache.dynamicGroupEntries then
		dynamicGroupEntries = cache.dynamicGroupEntries
		for i = 1, #(cache.placedEntries or {}) do
			local placed = cache.placedEntries[i]
			local column = placed and placed.column or nil
			local row = placed and placed.row or nil
			if column and row and column <= columns and row <= rows then slotEntryIds[((row - 1) * columns) + column] = placed.entryId end
		end
	else
		for _, entryId in ipairs(panel.order) do
			local entry = panel.entries[entryId]
			if entry and (type(filterFn) ~= "function" or filterFn(entry, entryId) ~= false) then
				local groupId = Helper.NormalizeFixedGroupId(entry.fixedGroupId)
				local group = groupId and ((groupById and groupById[groupId]) or Helper.GetFixedGroupById(panel, groupId)) or nil
				if group then
					if Helper.FixedGroupUsesStaticSlots(group) then
						local column = Helper.NormalizeSlotCoordinate(entry.slotColumn)
						local row = Helper.NormalizeSlotCoordinate(entry.slotRow)
						if
							column
							and row
							and column <= columns
							and row <= rows
							and column >= group.column
							and column <= (group.column + group.columns - 1)
							and row >= group.row
							and row <= (group.row + group.rows - 1)
						then
							slotEntryIds[((row - 1) * columns) + column] = entryId
						end
					else
						local list = dynamicGroupEntries[group.id]
						if not list then
							list = {}
							dynamicGroupEntries[group.id] = list
						end
						list[#list + 1] = entryId
					end
				else
					local column = Helper.NormalizeSlotCoordinate(entry.slotColumn)
					local row = Helper.NormalizeSlotCoordinate(entry.slotRow)
					if column and row and column <= columns and row <= rows then slotEntryIds[((row - 1) * columns) + column] = entryId end
				end
			end
		end
	end
	for i = 1, #groups do
		local group = groups[i]
		local list = group and not Helper.FixedGroupUsesStaticSlots(group) and dynamicGroupEntries[group.id] or nil
		if list then
			local useCenterGrowth = Helper.IsFixedGroupCenterGrowth(group)
			local targetIndices = getFixedGroupDynamicTargetIndices(group)
			local usePreparedTargets = cache and cache.boundsColumns == columns and cache.boundsRows == rows and targetIndices and not useCenterGrowth
			if usePreparedTargets then
				local limit = math.min(targetIndices and #targetIndices or 0, #list)
				for groupIndex = 1, limit do
					local targetIndex = targetIndices[groupIndex]
					if targetIndex and targetIndex <= count then slotEntryIds[targetIndex] = list[groupIndex] end
				end
			else
				local capacity = Helper.GetFixedGroupCapacity(group)
				local placementCount = useCenterGrowth and #list or capacity
				local limit = math.min(placementCount, #list)
				for groupIndex = 1, limit do
					local placement = Helper.GetFixedGroupDynamicPlacement(group, groupIndex, placementCount)
					local column = placement and placement.column or nil
					local row = placement and placement.row or nil
					if column and row and column <= columns and row <= rows then slotEntryIds[((row - 1) * columns) + column] = list[groupIndex] end
				end
			end
		end
	end
	return slotEntryIds, count, columns, rows
end

function Helper.NormalizeStrata(strata, fallback)
	if type(strata) == "string" then
		local upper = string.upper(strata)
		if Helper.VALID_STRATA[upper] then return upper end
	end
	if type(fallback) == "string" then
		local upper = string.upper(fallback)
		if Helper.VALID_STRATA[upper] then return upper end
	end
	return "MEDIUM"
end

-- Private read-only fallback; normalized settings still receive independent copies.
local defaultNormalizedColor = { 1, 1, 1, 1 }

function Helper.ResolveGlowClassColor(enabled, r, g, b, a)
	if enabled then
		local _, classToken = UnitClass("player")
		local color = classToken and RAID_CLASS_COLORS and RAID_CLASS_COLORS[classToken]
		if color then return color.r, color.g, color.b, a end
	end
	return r, g, b, a
end

function Helper.NormalizeColor(value, fallback)
	local ref = fallback or defaultNormalizedColor
	if type(value) ~= "table" then return { ref[1], ref[2], ref[3], ref[4] } end
	local r = value.r or value[1] or ref[1] or 1
	local g = value.g or value[2] or ref[2] or 1
	local b = value.b or value[3] or ref[3] or 1
	local a = value.a
	if a == nil then a = value[4] end
	if a == nil then a = ref[4] end
	if a == nil then a = 1 end
	if r < 0 then
		r = 0
	elseif r > 1 then
		r = 1
	end
	if g < 0 then
		g = 0
	elseif g > 1 then
		g = 1
	end
	if b < 0 then
		b = 0
	elseif b > 1 then
		b = 1
	end
	if a < 0 then
		a = 0
	elseif a > 1 then
		a = 1
	end
	return { r, g, b, a }
end

function Helper.ResolveColor(value, fallback)
	local ref = fallback or defaultNormalizedColor
	local r, g, b, a
	if type(value) == "table" then
		r = value.r or value[1] or ref[1] or 1
		g = value.g or value[2] or ref[2] or 1
		b = value.b or value[3] or ref[3] or 1
		a = value.a
		if a == nil then a = value[4] end
	else
		r = ref[1] or 1
		g = ref[2] or 1
		b = ref[3] or 1
		a = ref[4]
	end
	if a == nil then a = ref[4] end
	if a == nil then a = 1 end
	if r < 0 then
		r = 0
	elseif r > 1 then
		r = 1
	end
	if g < 0 then
		g = 0
	elseif g > 1 then
		g = 1
	end
	if b < 0 then
		b = 0
	elseif b > 1 then
		b = 1
	end
	if a < 0 then
		a = 0
	elseif a > 1 then
		a = 1
	end
	return r, g, b, a
end

Helper.craftingQuality = { cache = {}, pending = {}, requests = {} }

function Helper.HasCraftingQualityAPI()
	return C_TradeSkillUI and (C_TradeSkillUI.GetItemReagentQualityInfo or C_TradeSkillUI.GetItemCraftedQualityInfo) ~= nil
end

function Helper.ResolveShowCraftingQuality(layout, entry)
	if not entry then return false end
	if entry.showCraftingQualityUseGlobal ~= false then return layout and layout.showCraftingQuality == true or false end
	return entry.showCraftingQuality == true
end

function Helper.UpdateIconCraftingQuality(icon, entry, itemID, showIcon, texture, layout)
	if not icon then return end
	local state = Helper.craftingQuality
	state.pending[icon] = nil
	if icon.craftingQuality then icon.craftingQuality:Hide() end
	if not (Helper.ResolveShowCraftingQuality(layout, entry) and showIcon ~= false and Helper.HasCraftingQualityAPI()) then return end
	if (issecretvalue and issecretvalue(itemID)) or type(itemID) ~= "number" or itemID <= 0 then return end
	texture = texture or icon.texture
	if not texture then return end
	if C_Item and C_Item.IsItemDataCachedByID and not C_Item.IsItemDataCachedByID(itemID) then
		if not C_Item.RequestLoadItemDataByID then return end
		state.pending[icon] = { entry = entry, itemID = itemID, texture = texture, layout = layout }
		if not state.frame then
			state.frame = CreateFrame("Frame")
			state.frame:SetScript("OnEvent", function(_, _, loadedItemID, success)
				state.requests[loadedItemID] = nil
				for pendingIcon, pending in pairs(state.pending) do
					if pending.itemID == loadedItemID then
						state.pending[pendingIcon] = nil
						if success then Helper.UpdateIconCraftingQuality(pendingIcon, pending.entry, loadedItemID, true, pending.texture, pending.layout) end
					end
				end
				if not next(state.pending) then state.frame:UnregisterEvent("ITEM_DATA_LOAD_RESULT") end
			end)
		end
		state.frame:RegisterEvent("ITEM_DATA_LOAD_RESULT")
		if not state.requests[itemID] then
			state.requests[itemID] = true
			C_Item.RequestLoadItemDataByID(itemID)
		end
		return
	end
	local atlas = state.cache[itemID]
	if atlas == nil then
		local info
		for _, api in ipairs({ C_TradeSkillUI.GetItemReagentQualityInfo or false, C_TradeSkillUI.GetItemCraftedQualityInfo or false }) do
			if api then
				local ok, result = pcall(api, itemID)
				if ok and not (issecretvalue and issecretvalue(result)) and type(result) == "table" then info = result; break end
			end
		end
		atlas = info and info.iconInventory
		if (issecretvalue and issecretvalue(atlas)) or type(atlas) ~= "string" or atlas == "" then atlas = false end
		state.cache[itemID] = atlas
	end
	if not atlas then return end
	if not icon.craftingQuality then icon.craftingQuality = (icon.counterOverlay or icon.iconHolder or icon):CreateTexture(nil, "OVERLAY", nil, 7) end
	icon.craftingQuality:ClearAllPoints()
	icon.craftingQuality:SetPoint("TOPLEFT", texture, "TOPLEFT", -3, 2)
	icon.craftingQuality:SetAtlas(atlas, true)
	icon.craftingQuality:SetScale(Helper.ClampInt(layout and layout.craftingQualityScale, 25, 300, 100) / 100)
	icon.craftingQuality:Show()
end

function Helper.SetItemTooltip(tooltip, itemID)
	if not tooltip or not itemID then return end
	if tooltip.SetToyByItemID and PlayerHasToy and PlayerHasToy(itemID) then
		tooltip:SetToyByItemID(itemID)
	elseif tooltip.SetItemByID then
		tooltip:SetItemByID(itemID)
	end
end

function Helper.SetIconTooltipAnchor(tooltip, owner, useEditModePosition)
	local container = useEditModePosition == true and (_G.GameTooltipDefaultContainer or _G.SharedTooltipDefaultContainer)
	if not container then
		tooltip:SetOwner(owner, "ANCHOR_RIGHT")
		return
	end
	local point, _, _, offsetX, offsetY = container:GetPoint(1)
	if not point then
		tooltip:SetOwner(owner, "ANCHOR_RIGHT")
		return
	end
	-- Match the Edit Mode container's nearest corner, independently of cursor anchoring.
	if point ~= "BOTTOMRIGHT" and point ~= "BOTTOMLEFT" and point ~= "TOPRIGHT" and point ~= "TOPLEFT" then
		if point == "TOP" or point == "BOTTOM" then
			point = point .. (offsetX > 0 and "RIGHT" or "LEFT")
		elseif point == "LEFT" or point == "RIGHT" then
			point = (offsetY > 0 and "TOP" or "BOTTOM") .. point
		else
			point = (offsetY > 0 and "TOP" or "BOTTOM") .. (offsetX > 0 and "RIGHT" or "LEFT")
		end
	end
	tooltip:SetOwner(owner, "ANCHOR_NONE")
	tooltip:ClearAllPoints()
	tooltip:SetPoint(point, container, point)
end

function Helper.NormalizeAnchor(anchor, fallback)
	if anchor and Helper.VALID_ANCHORS[anchor] then return anchor end
	if fallback and Helper.VALID_ANCHORS[fallback] then return fallback end
	return "CENTER"
end

function Helper.NormalizeGrowthPoint(value, fallback)
	local anchor = Helper.NormalizeAnchor(value, fallback)
	if anchor == "TOP" or anchor == "CENTER" or anchor == "BOTTOM" then return "TOP" end
	if anchor == "TOPRIGHT" or anchor == "RIGHT" or anchor == "BOTTOMRIGHT" then return "TOPRIGHT" end
	return "TOPLEFT"
end

function Helper.SortRelativeFrameEntries(entries)
	table.sort(entries, function(left, right)
		if left.key == "UIParent" or right.key == "UIParent" then return left.key == "UIParent" and right.key ~= "UIParent" end
		local leftLabel = tostring(left.label or left.key)
		local rightLabel = tostring(right.label or right.key)
		if strcmputf8i then
			local comparison = strcmputf8i(leftLabel, rightLabel)
			if comparison ~= 0 then return comparison < 0 end
		else
			local leftLower, rightLower = leftLabel:lower(), rightLabel:lower()
			if leftLower ~= rightLower then return leftLower < rightLower end
		end
		return left.key < right.key
	end)
end

function Helper.BuildRelativeFrameMenu(root, entries, current, selectTarget)
	local groups, pinned = {}, {}
	for _, entry in ipairs(entries) do
		if entry.key == "UIParent" or entry.key == "EQOL_CooldownPanelsFakeCursor" then
			pinned[entry.key] = entry
		else
			local group = entry.menuGroup or "other"
			groups[group] = groups[group] or {}
			groups[group][#groups[group] + 1] = entry
		end
	end
	for _, key in ipairs({ "UIParent", "EQOL_CooldownPanelsFakeCursor" }) do
		local entry = pinned[key]
		if entry then root:CreateRadio(entry.label, function() return current == entry.key end, function() selectTarget(entry.key) end) end
	end
	local groupOrder = {
		{ key = "nameplates", label = L["Nameplate"] }, { key = "frames", label = L["Frames"] }, { key = "unitFrames", label = L["Unit Frames"] },
		{ key = "actionBars", label = L["ProfileImportProtectionActionBars"] }, { key = "cooldownPanels", label = L["Cooldown Panels"] },
		{ key = "resourceBars", label = L["Resource Bars"] }, { key = "cooldowns", label = L["Cooldown"] }, { key = "other", label = L["Other"] },
	}
	Helper.SortRelativeFrameEntries(groupOrder)
	for _, group in ipairs(groupOrder) do
		local options = groups[group.key]
		if options then
			local submenu = root:CreateButton(group.label)
			Helper.SortRelativeFrameEntries(options)
			for _, entry in ipairs(options) do
				submenu:CreateRadio(entry.label, function() return current == entry.key end, function() selectTarget(entry.key) end)
			end
		end
	end
end

function Helper.NormalizeRelativeFrameName(value)
	if type(value) ~= "string" or value == "" then return "UIParent" end
	if Helper.GENERIC_ANCHORS[value] then return value end
	local mapped = Helper.GENERIC_ANCHOR_BY_FRAME[value]
	if mapped then return mapped end
	return value
end

function Helper.NormalizeFontStyle(style, fallback)
	if addon.functions and addon.functions.GetFontFlagsForStyle then return addon.functions.GetFontFlagsForStyle(style, fallback) or "" end
	if style == nil then style = fallback end
	if style == nil then return nil end
	if style == "" or style == "NONE" then return "" end
	if style == "MONOCHROMEOUTLINE" or style == "OUTLINE,MONOCHROME" or style == "MONOCHROME,OUTLINE" then return "OUTLINE,MONOCHROME" end
	return style
end

function Helper.NormalizeFontStyleChoice(style, fallback)
	if addon.functions and addon.functions.NormalizeFontStyleChoice then
		return addon.functions.NormalizeFontStyleChoice(style, fallback, true)
	end
	if style == nil then style = fallback end
	if style == nil or style == "" then return "NONE" end
	if style == "OUTLINE,MONOCHROME" or style == "MONOCHROME,OUTLINE" then return "MONOCHROMEOUTLINE" end
	if Helper.VALID_FONT_STYLE[style] then return style end
	return "NONE"
end

function Helper.NormalizeOpacity(value, fallback)
	local resolvedFallback = fallback
	if resolvedFallback == nil then resolvedFallback = 1 end
	local num = Helper.ClampNumber(value, 0, 1, resolvedFallback)
	if num == nil then return resolvedFallback end
	return num
end

function Helper.ResolveFontPath(value, fallback)
	local useGlobalConfig = false
	if addon.functions and addon.functions.IsGlobalFontConfigValue and addon.functions.IsGlobalFontConfigValue(value) then
		useGlobalConfig = true
		value = nil
	end
	if addon.functions and addon.functions.IsGlobalFontConfigValue and addon.functions.IsGlobalFontConfigValue(fallback) then fallback = nil end
	local fallbackPath = fallback
	if useGlobalConfig and addon.functions and addon.functions.GetGlobalDefaultFontFace then
		local globalFace = addon.functions.GetGlobalDefaultFontFace()
		if type(globalFace) == "string" and globalFace ~= "" then fallbackPath = globalFace end
	end
	if type(fallbackPath) ~= "string" or fallbackPath == "" then
		if addon.functions and addon.functions.GetGlobalDefaultFontFace then fallbackPath = addon.functions.GetGlobalDefaultFontFace() end
	end
	if type(fallbackPath) ~= "string" or fallbackPath == "" then fallbackPath = STANDARD_TEXT_FONT end
	if addon.functions and addon.functions.ResolveFontFace then return addon.functions.ResolveFontFace(value, fallbackPath) or fallbackPath end
	if type(value) == "string" and value ~= "" and LSM then
		if LSM.IsValid and LSM:IsValid("font", value) then
			local fetched = LSM.Fetch and LSM:Fetch("font", value, true)
			if type(fetched) == "string" and fetched ~= "" then return fetched end
		end
		if LSM.HashTable then
			local hash = LSM:HashTable("font") or {}
			for _, fontPath in pairs(hash) do
				if fontPath == value then return value end
			end
		end
	end
	return fallbackPath
end

function Helper.SetFont(fontString, fontPath, fontSize, fontStyle, fallbackPath)
	if not (fontString and fontString.SetFont and fontPath) then return false end
	if addon.functions and addon.functions.SetFontWithFallback then return addon.functions.SetFontWithFallback(fontString, fontPath, fontSize, fontStyle, fallbackPath) end
	local ok, applied = pcall(fontString.SetFont, fontString, fontPath, fontSize, fontStyle)
	if ok and applied ~= false then return true end

	local fallback = Helper.ResolveFontPath(nil, fallbackPath or STANDARD_TEXT_FONT)
	if not fallback or fallback == fontPath then return false end
	ok, applied = pcall(fontString.SetFont, fontString, fallback, fontSize, fontStyle)
	return ok and applied ~= false
end

function Helper.GetCountFontDefaults(frame)
	if frame then
		local icon = frame.icons and frame.icons[1]
		if icon and icon.count and icon.count.GetFont then return icon.count:GetFont() end
	end
	local fallback = (addon.functions and addon.functions.GetGlobalDefaultFontFace and addon.functions.GetGlobalDefaultFontFace())
		or (addon.variables and addon.variables.defaultFont)
		or (LSM and LSM:Fetch("font", LSM.DefaultMedia.font))
		or STANDARD_TEXT_FONT
	return fallback, 12, globalFontStyleKey()
end

function Helper.GetChargesFontDefaults(frame)
	if frame then
		local icon = frame.icons and frame.icons[1]
		if icon and icon.charges and icon.charges.GetFont then return icon.charges:GetFont() end
	end
	return Helper.GetCountFontDefaults()
end

function Helper.GetFontOptions(defaultPath)
	local list = {}
	local seen = {}
	local globalFontKey = addon.functions and addon.functions.GetGlobalFontConfigKey and addon.functions.GetGlobalFontConfigKey() or "__EQOL_GLOBAL_FONT__"
	local globalFontLabel = addon.functions and addon.functions.GetGlobalFontConfigLabel and addon.functions.GetGlobalFontConfigLabel() or "Use global font config"
	local function add(path, label)
		if type(path) ~= "string" or path == "" then return end
		local key = string.lower(path)
		if seen[key] then return end
		seen[key] = true
		list[#list + 1] = { value = path, label = label }
	end
	local names = addon.functions and addon.functions.GetLSMMediaNames and addon.functions.GetLSMMediaNames("font") or {}
	local hash = addon.functions and addon.functions.GetLSMMediaHash and addon.functions.GetLSMMediaHash("font") or {}
	for i = 1, #names do
		local name = names[i]
		local path = hash[name]
		add(path, tostring(name))
	end
	if defaultPath then add(defaultPath, DEFAULT) end
	table.insert(list, 1, { value = globalFontKey, label = globalFontLabel })
	return list
end

function Helper.Utf8Iter(str) return (str or ""):gmatch("[%z\1-\127\194-\244][\128-\191]*") end

function Helper.Utf8Len(str)
	local len = 0
	for _ in Helper.Utf8Iter(str) do
		len = len + 1
	end
	return len
end

function Helper.Utf8Sub(str, i, j)
	str = str or ""
	if str == "" then return "" end
	i = i or 1
	j = j or -1
	if i < 1 then i = 1 end
	local len = Helper.Utf8Len(str)
	if j < 0 then j = len + j + 1 end
	if j > len then j = len end
	if i > j then return "" end
	local pos = 1
	local startByte, endByte
	local idx = 0
	for char in Helper.Utf8Iter(str) do
		idx = idx + 1
		if idx == i then startByte = pos end
		if idx == j then
			endByte = pos + #char - 1
			break
		end
		pos = pos + #char
	end
	return str:sub(startByte or 1, endByte or #str)
end

function Helper.EllipsizeFontString(fontString, text, maxWidth)
	if not fontString or maxWidth <= 0 then return text end
	text = text or ""
	fontString:SetText(text)
	if fontString:GetStringWidth() <= maxWidth then return text end
	local ellipsis = "..."
	fontString:SetText(ellipsis)
	if fontString:GetStringWidth() > maxWidth then return ellipsis end
	local length = Helper.Utf8Len(text)
	local low, high = 1, length
	local best = ellipsis
	while low <= high do
		local mid = math.floor((low + high) / 2)
		local candidate = Helper.Utf8Sub(text, 1, mid) .. ellipsis
		fontString:SetText(candidate)
		if fontString:GetStringWidth() <= maxWidth then
			best = candidate
			low = mid + 1
		else
			high = mid - 1
		end
	end
	return best
end

function Helper.SetButtonTextEllipsized(button, text)
	if not button then return end
	local fontString = button.Text or button:GetFontString()
	if not fontString then
		button:SetText(text or "")
		return
	end
	local maxWidth = (button:GetWidth() or 0) - 12
	if maxWidth <= 0 then
		button:SetText(text or "")
		return
	end
	fontString:SetWidth(maxWidth)
	if fontString.SetMaxLines then fontString:SetMaxLines(1) end
	if fontString.SetWordWrap then fontString:SetWordWrap(false) end
	button:SetText(Helper.EllipsizeFontString(fontString, text or "", maxWidth))
end

function Helper.CreateLabel(parent, text, size, style)
	local label = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	label:SetText(text or "")
	label:SetFont((addon.variables and addon.variables.defaultFont) or label:GetFont(), size or 12, style or "OUTLINE")
	label:SetTextColor(1, 0.82, 0, 1)
	return label
end

function Helper.CreateButton(parent, text, width, height)
	local btn = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
	btn:SetText(text or "")
	btn:SetSize(width or 120, height or 22)
	return btn
end

function Helper.CreateEditBox(parent, width, height)
	local box = CreateFrame("EditBox", nil, parent, "InputBoxTemplate")
	box:SetSize(width or 120, height or 22)
	box:SetAutoFocus(false)
	box:SetFontObject(GameFontHighlightSmall)
	return box
end

function Helper.CreateCheck(parent, text)
	local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
	cb.Text:SetText(text or "")
	cb.Text:SetTextColor(1, 1, 1, 1)
	return cb
end

function Helper.CreateSlider(parent, width, minValue, maxValue, step)
	local slider = CreateFrame("Slider", nil, parent, "OptionsSliderTemplate")
	slider:SetMinMaxValues(minValue or 0, maxValue or 1)
	slider:SetValueStep(step or 1)
	slider:SetObeyStepOnDrag(true)
	slider:SetWidth(width or 180)
	if slider.Low then slider.Low:SetText(tostring(minValue or 0)) end
	if slider.High then slider.High:SetText(tostring(maxValue or 1)) end
	return slider
end

function Helper.CreateRowButton(parent, height)
	local row = CreateFrame("Button", nil, parent, "BackdropTemplate")
	row:SetHeight(height or 28)
	row.bg = row:CreateTexture(nil, "BACKGROUND")
	row.bg:SetAllPoints(row)
	row.bg:SetColorTexture(0, 0, 0, 0.2)
	row.highlight = row:CreateTexture(nil, "HIGHLIGHT")
	row.highlight:SetAllPoints(row)
	row.highlight:SetColorTexture(1, 1, 1, 0.06)
	return row
end

local function spellHasCharges(spellId)
	if not spellId then return false end
	if not (C_Spell and C_Spell.GetSpellCharges) then return false end
	local info = C_Spell.GetSpellCharges(spellId)
	if type(info) ~= "table" then return false end
	local issecretvalue = _G.issecretvalue
	local maxCharges = info.maxCharges
	if issecretvalue and issecretvalue(maxCharges) then return false end
	if type(maxCharges) ~= "number" then return false end
	return maxCharges > 1
end

function Helper.CopyTableShallow(source)
	local result = {}
	if source then
		for k, v in pairs(source) do
			result[k] = v
		end
	end
	return result
end

function Helper.CopyTableDeep(source, seen)
	if type(source) ~= "table" then return source end
	if addon.functions and addon.functions.copyTable then return addon.functions.copyTable(source) end
	if CopyTable then return CopyTable(source) end
	seen = seen or {}
	if seen[source] then return seen[source] end
	local result = {}
	seen[source] = result
	for key, value in pairs(source) do
		local copiedKey = type(key) == "table" and Helper.CopyTableDeep(key, seen) or key
		result[copiedKey] = Helper.CopyTableDeep(value, seen)
	end
	return result
end

local function isStorageEmptyTable(value) return type(value) == "table" and next(value) == nil end

local function isStorageColorLikeTable(value)
	if type(value) ~= "table" then return false end
	return value.r ~= nil or value.g ~= nil or value.b ~= nil or value.a ~= nil or value[1] ~= nil or value[2] ~= nil or value[3] ~= nil or value[4] ~= nil
end

local function storageValuesEqual(left, right, seen)
	if left == right then return true end
	local leftType = type(left)
	local rightType = type(right)
	if leftType ~= rightType then return false end
	if leftType ~= "table" then return false end
	if isStorageColorLikeTable(left) and isStorageColorLikeTable(right) then
		local lr, lg, lb, la = Helper.ResolveColor(left, right)
		local rr, rg, rb, ra = Helper.ResolveColor(right, right)
		return lr == rr and lg == rg and lb == rb and la == ra
	end
	seen = seen or {}
	if seen[left] == right then return true end
	seen[left] = right
	for key, value in pairs(left) do
		if not storageValuesEqual(value, right[key], seen) then return false end
	end
	for key in pairs(right) do
		if left[key] == nil then return false end
	end
	return true
end

local function pruneStorageKeysMatchingDefaults(target, defaultResolver)
	if type(target) ~= "table" or type(defaultResolver) ~= "function" then return end
	for key, value in pairs(target) do
		local defaultValue = defaultResolver(key, value)
		if defaultValue ~= nil and storageValuesEqual(value, defaultValue) then target[key] = nil end
	end
end

local function pruneInternalStorageKeys(root, seen)
	if type(root) ~= "table" then return end
	seen = seen or {}
	if seen[root] then return end
	seen[root] = true
	for key, value in pairs(root) do
		if type(key) == "string" and (key == "_orderDirty" or string.match(key, "^_eqol")) then
			root[key] = nil
		elseif type(value) == "table" then
			pruneInternalStorageKeys(value, seen)
		end
	end
end

local function getStorageBarsDefaults()
	local bars = CooldownPanels and CooldownPanels.Bars or nil
	local defaults = type(bars) == "table" and type(bars.DEFAULTS) == "table" and bars.DEFAULTS or nil
	local colors = type(bars) == "table" and type(bars.COLORS) == "table" and bars.COLORS or nil
	return defaults, colors
end

local function getStorageBarColorDefault(mode, barsDefaults, barsColors)
	local normalizedMode = type(mode) == "string" and string.upper(mode) or nil
	if normalizedMode == "CHARGES" and type(barsColors) == "table" and type(barsColors.CHARGES) == "table" then return barsColors.CHARGES end
	if normalizedMode == "STACKS" and type(barsColors) == "table" and type(barsColors.STACKS) == "table" then return barsColors.STACKS end
	if type(barsColors) == "table" and type(barsColors.COOLDOWN) == "table" then return barsColors.COOLDOWN end
	return barsDefaults and barsDefaults.barColor or nil
end

local function getStorageRootEntryDefault(rootEntryDefaults, key, barsDefaults, barsColors)
	if key == "barColor" then
		local mode = rootEntryDefaults and rootEntryDefaults.barMode or (barsDefaults and barsDefaults.barMode)
		return getStorageBarColorDefault(mode, barsDefaults, barsColors)
	end
	if Helper.ENTRY_DEFAULTS[key] ~= nil then return Helper.ENTRY_DEFAULTS[key] end
	if barsDefaults and barsDefaults[key] ~= nil then return barsDefaults[key] end
	return nil
end

local function getStorageEntryDefault(entry, entryDefaults, key, barsDefaults, barsColors)
	if key == "customCooldownDurationTalentEnabled" then
		-- Keep an explicit opt-out so a reload cannot reapply the preset rule.
		local presets = CooldownPanels.AuraPresets
		if presets and presets.GetSpellCooldownTalentRule and presets:GetSpellCooldownTalentRule(entry.spellID) then return nil end
	end
	if key == "barColor" then
		if entryDefaults and entryDefaults.barColor ~= nil then return entryDefaults.barColor end
		local mode = entry and entry.barMode
		if mode == nil and entryDefaults then mode = entryDefaults.barMode end
		if mode == nil and barsDefaults then mode = barsDefaults.barMode end
		return getStorageBarColorDefault(mode, barsDefaults, barsColors)
	end
	if
		entry
		and entry.type == "SPELL"
		and (key == "showCharges" or key == "showChargesUseGlobal" or key == "showStacks" or key == "showStacksUseGlobal")
	then
		return nil
	end
	if entryDefaults and entryDefaults[key] ~= nil then return entryDefaults[key] end
	if Helper.ENTRY_DEFAULTS[key] ~= nil then return Helper.ENTRY_DEFAULTS[key] end
	if barsDefaults and barsDefaults[key] ~= nil then return barsDefaults[key] end
	return nil
end

function Helper.PruneEntryForStorage(entry, defaults)
	if type(entry) ~= "table" then return end
	defaults = defaults or {}
	local entryDefaults = type(defaults.entry) == "table" and defaults.entry or nil
	local barsDefaults, barsColors = getStorageBarsDefaults()
	entry.id = nil
	entry.customIconID = nil
	entry.ignoreMasque = nil
	entry.glowDuration = nil
	entry.stateTextureType = nil
	entry.stateTextureAtlas = nil
	entry.stateTextureFileID = nil
	entry.fixedGroupIconSizeInherited = nil
	entry.fixedGroupIconSizePrevUseGlobal = nil
	entry.fixedGroupIconSizePrev = nil
	if entry.fixedGroupId ~= nil and entry.slotColumn ~= nil and entry.slotRow ~= nil then entry.slotIndex = nil end
	pruneStorageKeysMatchingDefaults(entry, function(key)
		return getStorageEntryDefault(entry, entryDefaults, key, barsDefaults, barsColors)
	end)
end

function Helper.PrunePanelForStorage(panel, defaults)
	if type(panel) ~= "table" then return end
	defaults = defaults or {}
	local layoutDefaults = type(defaults.layout) == "table" and defaults.layout or nil
	panel.id = nil
	panel.editorGroup = nil
	if type(panel.anchor) == "table" then
		local anchor = panel.anchor
		if anchor.point ~= nil and anchor.relativePoint ~= nil and anchor.x ~= nil and anchor.y ~= nil and type(anchor.relativeFrame) == "string" and anchor.relativeFrame ~= "" then
			panel.point = nil
			panel.x = nil
			panel.y = nil
		end
	end
	if type(panel.layout) == "table" then
		panel.layout.readyGlowDuration = nil
		if isStorageEmptyTable(panel.layout.fixedGroups) then panel.layout.fixedGroups = nil end
		pruneStorageKeysMatchingDefaults(panel.layout, function(key)
			if layoutDefaults and layoutDefaults[key] ~= nil then return layoutDefaults[key] end
			return Helper.PANEL_LAYOUT_DEFAULTS[key]
		end)
	end
	if type(panel.entries) == "table" then
		for _, entry in pairs(panel.entries) do
			Helper.PruneEntryForStorage(entry, defaults)
		end
	end
end

function Helper.PruneRootForStorage(root)
	if type(root) ~= "table" then return end
	pruneInternalStorageKeys(root)
	if type(root.auraPresetExclusions) == "table" then
		for presetKey, exclusions in pairs(root.auraPresetExclusions) do
			if type(exclusions) ~= "table" or not next(exclusions) then root.auraPresetExclusions[presetKey] = nil end
		end
		if not next(root.auraPresetExclusions) then root.auraPresetExclusions = nil end
	end
	if isStorageEmptyTable(root.trinketSlotItemExclusions) then root.trinketSlotItemExclusions = nil end
	local barsDefaults, barsColors = getStorageBarsDefaults()
	if type(root.defaults) == "table" then
		if type(root.defaults.layout) == "table" then
			root.defaults.layout.readyGlowDuration = nil
			pruneStorageKeysMatchingDefaults(root.defaults.layout, function(key) return Helper.PANEL_LAYOUT_DEFAULTS[key] end)
			if not next(root.defaults.layout) then root.defaults.layout = nil end
		end
		if type(root.defaults.entry) == "table" then
			root.defaults.entry.glowDuration = nil
			pruneStorageKeysMatchingDefaults(root.defaults.entry, function(key)
				return getStorageRootEntryDefault(root.defaults.entry, key, barsDefaults, barsColors)
			end)
			if not next(root.defaults.entry) then root.defaults.entry = nil end
		end
		if not next(root.defaults) then root.defaults = nil end
	end
	local defaults = {
		layout = type(root.defaults) == "table" and type(root.defaults.layout) == "table" and root.defaults.layout or nil,
		entry = type(root.defaults) == "table" and type(root.defaults.entry) == "table" and root.defaults.entry or nil,
	}
	if type(root.panels) == "table" then
		for _, panel in pairs(root.panels) do
			Helper.PrunePanelForStorage(panel, defaults)
		end
	end
end

function Helper.NormalizeBool(value, fallback)
	if value == nil then return fallback end
	return value and true or false
end

function Helper.GetNextNumericId(map, start)
	local maxId = tonumber(start) or 0
	if map then
		for key in pairs(map) do
			local num = tonumber(key)
			if num and num > maxId then maxId = num end
		end
	end
	return maxId + 1
end

function Helper.CreateRoot()
	return {
		version = 3,
		auraPresetExclusions = {},
		trinketSlotItemExclusions = {},
		panels = {},
		order = {},
		selectedPanel = nil,
		defaults = {
			layout = Helper.CopyTableShallow(Helper.PANEL_LAYOUT_DEFAULTS),
			entry = Helper.CopyTableShallow(Helper.ENTRY_DEFAULTS),
		},
	}
end

function Helper.NormalizeRoot(root)
	if type(root) ~= "table" then return Helper.CreateRoot() end
	if type(root.version) ~= "number" then root.version = 1 end
	if type(root.auraPresetExclusions) ~= "table" then root.auraPresetExclusions = {} end
	for presetKey, exclusions in pairs(root.auraPresetExclusions) do
		if type(presetKey) ~= "string" or type(exclusions) ~= "table" then
			root.auraPresetExclusions[presetKey] = nil
		else
			for storedSpellID, excluded in pairs(exclusions) do
				local spellID = tonumber(storedSpellID)
				if excluded ~= true or not spellID or spellID <= 0 then
					exclusions[storedSpellID] = nil
				elseif storedSpellID ~= spellID then
					exclusions[storedSpellID] = nil
					exclusions[spellID] = true
				end
			end
			if not next(exclusions) then root.auraPresetExclusions[presetKey] = nil end
		end
	end
	if type(root.trinketSlotItemExclusions) ~= "table" then root.trinketSlotItemExclusions = {} end
	for storedItemID, excluded in pairs(root.trinketSlotItemExclusions) do
		local itemID = tonumber(storedItemID)
		if excluded ~= true or not itemID or itemID <= 0 then
			root.trinketSlotItemExclusions[storedItemID] = nil
		elseif storedItemID ~= itemID then
			root.trinketSlotItemExclusions[storedItemID] = nil
			root.trinketSlotItemExclusions[itemID] = true
		end
	end
	if type(root.panels) ~= "table" then root.panels = {} end
	if type(root.order) ~= "table" then root.order = {} end
	if type(root.defaults) ~= "table" then root.defaults = {} end
	if type(root.defaults.layout) ~= "table" then
		root.defaults.layout = Helper.CopyTableShallow(Helper.PANEL_LAYOUT_DEFAULTS)
	else
		for key, value in pairs(Helper.PANEL_LAYOUT_DEFAULTS) do
			if root.defaults.layout[key] == nil then root.defaults.layout[key] = value end
		end
	end
	if type(root.defaults.entry) ~= "table" then
		root.defaults.entry = Helper.CopyTableShallow(Helper.ENTRY_DEFAULTS)
	else
		for key, value in pairs(Helper.ENTRY_DEFAULTS) do
			if root.defaults.entry[key] == nil then root.defaults.entry[key] = value end
		end
	end
	root.defaults.layout.stackFontStyle = migrateLegacyPanelFontStyleDefault(root.defaults.layout.stackFontStyle, "OUTLINE")
	root.defaults.layout.chargesFontStyle = migrateLegacyPanelFontStyleDefault(root.defaults.layout.chargesFontStyle, "OUTLINE")
	root.defaults.layout.keybindFontStyle = migrateLegacyPanelFontStyleDefault(root.defaults.layout.keybindFontStyle, "OUTLINE")
	root.defaults.layout.cooldownTextStyle = migrateLegacyPanelFontStyleDefault(root.defaults.layout.cooldownTextStyle, "NONE")
	root.defaults.layout.staticTextStyle = migrateLegacyPanelFontStyleDefault(root.defaults.layout.staticTextStyle, "OUTLINE")
	root.defaults.entry.stackFontStyle = migrateLegacyPanelFontStyleDefault(root.defaults.entry.stackFontStyle, "OUTLINE")
	root.defaults.entry.chargesFontStyle = migrateLegacyPanelFontStyleDefault(root.defaults.entry.chargesFontStyle, "OUTLINE")
	root.defaults.entry.cooldownTextStyle = migrateLegacyPanelFontStyleDefault(root.defaults.entry.cooldownTextStyle, "NONE")
	root.defaults.entry.staticTextStyle = migrateLegacyPanelFontStyleDefault(root.defaults.entry.staticTextStyle, "OUTLINE")
	root.defaults.entry.alwaysShow = Helper.ENTRY_DEFAULTS.alwaysShow
	root.defaults.entry.showCooldown = Helper.ENTRY_DEFAULTS.showCooldown
	root.defaults.entry.showCooldownText = Helper.ENTRY_DEFAULTS.showCooldownText
	root.defaults.entry.showCooldownTextUseGlobal = Helper.ENTRY_DEFAULTS.showCooldownTextUseGlobal
	root.defaults.entry.cooldownVisibilityUseGlobal = Helper.ENTRY_DEFAULTS.cooldownVisibilityUseGlobal
	root.defaults.entry.hideOnCooldown = Helper.ENTRY_DEFAULTS.hideOnCooldown
	root.defaults.entry.showOnCooldown = Helper.ENTRY_DEFAULTS.showOnCooldown
	root.defaults.entry.showCharges = Helper.ENTRY_DEFAULTS.showCharges
	root.defaults.entry.showChargesUseGlobal = Helper.ENTRY_DEFAULTS.showChargesUseGlobal
	root.defaults.entry.showStacks = Helper.ENTRY_DEFAULTS.showStacks
	root.defaults.entry.showStacksUseGlobal = Helper.ENTRY_DEFAULTS.showStacksUseGlobal
	root.defaults.entry.glowReady = Helper.ENTRY_DEFAULTS.glowReady
	root.defaults.entry.readyGlowCheckPower = Helper.ENTRY_DEFAULTS.readyGlowCheckPower
	root.defaults.entry.readyGlowCheckPowerUseGlobal = Helper.ENTRY_DEFAULTS.readyGlowCheckPowerUseGlobal
	root.defaults.entry.pandemicGlow = Helper.ENTRY_DEFAULTS.pandemicGlow
	root.defaults.entry.checkPower = Helper.ENTRY_DEFAULTS.checkPower
	root.defaults.entry.checkPowerUseGlobal = Helper.ENTRY_DEFAULTS.checkPowerUseGlobal
	root.defaults.entry.hideWhenNoResource = Helper.ENTRY_DEFAULTS.hideWhenNoResource
	root.defaults.entry.hideWhenNoResourceUseGlobal = Helper.ENTRY_DEFAULTS.hideWhenNoResourceUseGlobal
	root.defaults.entry.procGlowEnabled = Helper.ENTRY_DEFAULTS.procGlowEnabled
	root.defaults.entry.procGlowUseGlobal = Helper.ENTRY_DEFAULTS.procGlowUseGlobal
	root.defaults.entry.glowDuration = Helper.ENTRY_DEFAULTS.glowDuration
	root.defaults.entry.auraAppliedSound = Helper.ENTRY_DEFAULTS.auraAppliedSound
	root.defaults.entry.auraAppliedSoundFile = Helper.ENTRY_DEFAULTS.auraAppliedSoundFile
	root.defaults.entry.auraApplicationsIncreasedSound = Helper.ENTRY_DEFAULTS.auraApplicationsIncreasedSound
	root.defaults.entry.auraApplicationsIncreasedSoundFile = Helper.ENTRY_DEFAULTS.auraApplicationsIncreasedSoundFile
	root.defaults.entry.auraRemovedSound = Helper.ENTRY_DEFAULTS.auraRemovedSound
	root.defaults.entry.auraRemovedSoundFile = Helper.ENTRY_DEFAULTS.auraRemovedSoundFile
	root.defaults.entry.soundReady = Helper.ENTRY_DEFAULTS.soundReady
	root.defaults.entry.soundReadyFile = Helper.ENTRY_DEFAULTS.soundReadyFile
	return root
end

function Helper.NormalizeHeroSpecFilter(entry)
	local filter = {}
	if type(entry.heroSpecFilter) == "table" then
		for key, selected in pairs(entry.heroSpecFilter) do
			local id = tonumber(key)
			if selected == true and id and id > 0 and id == math.floor(id) then filter[id] = true end
		end
	else
		local id = tonumber(entry.heroSpecID)
		if id and id > 0 and id == math.floor(id) then filter[id] = true end
	end
	entry.heroSpecFilter = next(filter) and filter or nil
	entry.heroSpecID = nil
end

function Helper.IsHeroSpecSelected(entry, id)
	if not entry or not id then return false end
	if type(entry.heroSpecFilter) == "table" then return entry.heroSpecFilter[id] == true or entry.heroSpecFilter[tostring(id)] == true end
	return entry.heroSpecID == id
end

function Helper.IsHeroSpecFilterEnabled(entry)
	if not entry then return false end
	if entry.heroSpecEnabled ~= nil then return entry.heroSpecEnabled == true end
	return entry.heroSpecFilter ~= nil or entry.heroSpecID ~= nil
end

function Helper.UpdatePanelEntrySpecFilterState(panel)
	if type(panel) ~= "table" or type(panel.entries) ~= "table" then return end
	Helper.entrySpecFilterPanels = Helper.entrySpecFilterPanels or setmetatable({}, { __mode = "k" })
	Helper.entrySpecFilterGenerations = Helper.entrySpecFilterGenerations or setmetatable({}, { __mode = "k" })
	for _, entry in pairs(panel.entries) do
		if CooldownPanels.EntryHasSpecFilter and CooldownPanels.EntryHasSpecFilter(entry) then
			Helper.entrySpecFilterPanels[panel] = true
			Helper.entrySpecFilterGenerations[panel] = (Helper.entrySpecFilterGenerations[panel] or 0) + 1
			return
		end
		if Helper.IsHeroSpecFilterEnabled(entry) and CooldownPanels.GetEntryHeroSpecOptions then
			Helper.entrySpecFilterPanels[panel] = true
			Helper.entrySpecFilterGenerations[panel] = (Helper.entrySpecFilterGenerations[panel] or 0) + 1
			return
		end
		local filter = entry and entry.specFilter
		if type(filter) == "table" then
			for _, enabled in pairs(filter) do
				if enabled == true then
					Helper.entrySpecFilterPanels[panel] = true
					Helper.entrySpecFilterGenerations[panel] = (Helper.entrySpecFilterGenerations[panel] or 0) + 1
					return
				end
			end
		end
	end
	Helper.entrySpecFilterPanels[panel] = nil
	Helper.entrySpecFilterGenerations[panel] = (Helper.entrySpecFilterGenerations[panel] or 0) + 1
end

function Helper.PanelHasEntrySpecFilter(panel)
	return Helper.entrySpecFilterPanels and Helper.entrySpecFilterPanels[panel] == true or false
end

function Helper.GetPanelEntrySpecFilterGeneration(panel)
	return Helper.entrySpecFilterGenerations and Helper.entrySpecFilterGenerations[panel] or 0
end

function Helper.NormalizePanel(panel, defaults)
	if type(panel) ~= "table" then return end
	Helper.BindPanelBarEntries(panel)
	defaults = defaults or {}
	local layoutDefaults = defaults.layout or Helper.PANEL_LAYOUT_DEFAULTS
	if type(panel.layout) ~= "table" then panel.layout = {} end
	Helper.InvalidateBarPanelStyle(panel.layout)
	Helper.InvalidateFixedLayoutCache(panel)
	if panel.layout.hoverBuffPanel == true and CooldownPanels.HoverBuffPanel then panel.layout.layoutMode = "HOVER_BUFF" end
	panel.layout.hoverBuffPanel = nil
	if panel.layout.layoutMode == "HOVER_BUFF" and not CooldownPanels.HoverBuffPanel then panel.layout.layoutMode = "GRID" end
	local hadKeybindsEnabled = panel.layout.keybindsEnabled
	local hadChargesCooldown = panel.layout.showChargesCooldown
	for key, value in pairs(layoutDefaults) do
		if panel.layout[key] == nil then panel.layout[key] = value end
	end
	panel.layout.tooltipUseEditModePosition = panel.layout.tooltipUseEditModePosition == true
	panel.layout.fixedSlotCount = Helper.NormalizeFixedSlotCount(panel.layout.fixedSlotCount, layoutDefaults.fixedSlotCount or Helper.PANEL_LAYOUT_DEFAULTS.fixedSlotCount or 0)
	panel.layout.fixedGridColumns = Helper.NormalizeFixedGridSize(panel.layout.fixedGridColumns, layoutDefaults.fixedGridColumns or Helper.PANEL_LAYOUT_DEFAULTS.fixedGridColumns or 0)
	panel.layout.fixedGridRows = Helper.NormalizeFixedGridSize(panel.layout.fixedGridRows, layoutDefaults.fixedGridRows or Helper.PANEL_LAYOUT_DEFAULTS.fixedGridRows or 0)
	Helper.NormalizeFixedGroups(panel.layout)
	panel.layout.barPanelWidth = Helper.ClampInt(panel.layout.barPanelWidth, 5, 2000, 26)
	panel.layout.barPanelHeight = Helper.ClampInt(panel.layout.barPanelHeight, 5, 2000, 240)
	panel.layout.barPanelIconSize = Helper.ClampInt(panel.layout.barPanelIconSize, 8, 128, 18)
	panel.layout.barPanelOrientation = panel.layout.barPanelOrientation == "HORIZONTAL" and "HORIZONTAL" or "VERTICAL"
	panel.layout.panelWidthMode = panel.layout.panelWidthMode == "FIXED" and "FIXED" or panel.layout.panelWidthMode == "PANEL" and "PANEL" or panel.layout.panelWidthMode == "ELEMENT" and "ELEMENT" or "AUTO"
	panel.layout.panelWidth = Helper.ClampNumber(panel.layout.panelWidth, 12, 4096, 320)
	panel.layout.panelWidthSource = tonumber(panel.layout.panelWidthSource) or 0
	panel.layout.panelWidthElement = Helper.NormalizeRelativeFrameName(panel.layout.panelWidthElement)
	panel.layout.iconSizeSeparate = panel.layout.iconSizeSeparate == true
	panel.layout.iconWidth = Helper.ClampInt(panel.layout.iconWidth, 12, 128, panel.layout.iconSize or layoutDefaults.iconWidth or Helper.PANEL_LAYOUT_DEFAULTS.iconWidth or 36)
	panel.layout.iconHeight = Helper.ClampInt(panel.layout.iconHeight, 12, 128, panel.layout.iconSize or layoutDefaults.iconHeight or Helper.PANEL_LAYOUT_DEFAULTS.iconHeight or 36)
	panel.layout.iconShape = Helper.NormalizeIconShape(panel.layout.iconShape, layoutDefaults.iconShape or Helper.PANEL_LAYOUT_DEFAULTS.iconShape)
	panel.layout.spacing = Helper.ClampInt(panel.layout.spacing, 0, Helper.SPACING_RANGE or 200, layoutDefaults.spacing or Helper.PANEL_LAYOUT_DEFAULTS.spacing or 2)
	panel.layout.radialArcDegrees = Helper.ClampInt(
		panel.layout.radialArcDegrees,
		Helper.RADIAL_ARC_DEGREES_MIN or 15,
		Helper.RADIAL_ARC_DEGREES_MAX or 360,
		layoutDefaults.radialArcDegrees or Helper.PANEL_LAYOUT_DEFAULTS.radialArcDegrees or 360
	)
	panel.layout.procGlowEnabled = panel.layout.procGlowEnabled ~= false
	panel.layout.glowReady = panel.layout.glowReady == true
	panel.layout.hideGlowOutOfCombat = panel.layout.hideGlowOutOfCombat == true
	if panel.layout.procGlowStyle ~= nil then panel.layout.procGlowStyle = Helper.NormalizeGlowStyle(panel.layout.procGlowStyle, nil) end
	if panel.layout.procGlowInset ~= nil then panel.layout.procGlowInset = Helper.NormalizeGlowInset(panel.layout.procGlowInset, nil) end
	panel.layout.readyGlowStyle = Helper.NormalizeGlowStyle(panel.layout.readyGlowStyle, layoutDefaults.readyGlowStyle or Helper.PANEL_LAYOUT_DEFAULTS.readyGlowStyle)
	panel.layout.pandemicGlowStyle =
		Helper.NormalizeGlowStyle(panel.layout.pandemicGlowStyle, layoutDefaults.pandemicGlowStyle or panel.layout.readyGlowStyle or Helper.PANEL_LAYOUT_DEFAULTS.readyGlowStyle)
	panel.layout.readyGlowColor = Helper.NormalizeColor(panel.layout.readyGlowColor, layoutDefaults.readyGlowColor or Helper.PANEL_LAYOUT_DEFAULTS.readyGlowColor)
	panel.layout.readyGlowInset = Helper.NormalizeGlowInset(panel.layout.readyGlowInset, layoutDefaults.readyGlowInset or Helper.PANEL_LAYOUT_DEFAULTS.readyGlowInset or 0)
	panel.layout.pandemicGlowInset =
		Helper.NormalizeGlowInset(panel.layout.pandemicGlowInset, layoutDefaults.pandemicGlowInset or panel.layout.readyGlowInset or Helper.PANEL_LAYOUT_DEFAULTS.readyGlowInset or 0)
	panel.layout.glowPixelBorder = panel.layout.glowPixelBorder == true
	panel.layout.glowPixelCount = Helper.NormalizeGlowPixelCount(panel.layout.glowPixelCount, layoutDefaults.glowPixelCount or Helper.PANEL_LAYOUT_DEFAULTS.glowPixelCount or 8)
	panel.layout.glowPixelSpeed = Helper.NormalizeGlowPixelSpeed(panel.layout.glowPixelSpeed, layoutDefaults.glowPixelSpeed or Helper.PANEL_LAYOUT_DEFAULTS.glowPixelSpeed or 0.25)
	panel.layout.glowPixelThickness =
		Helper.NormalizeGlowPixelThickness(panel.layout.glowPixelThickness, layoutDefaults.glowPixelThickness or Helper.PANEL_LAYOUT_DEFAULTS.glowPixelThickness or 2)
	panel.layout.pandemicGlowColor = Helper.NormalizeColor(
		panel.layout.pandemicGlowColor,
		layoutDefaults.pandemicGlowColor or panel.layout.readyGlowColor or Helper.PANEL_LAYOUT_DEFAULTS.pandemicGlowColor or Helper.PANEL_LAYOUT_DEFAULTS.readyGlowColor
	)
	panel.layout.readyGlowDuration = 0
	panel.layout.readyGlowCheckPower = panel.layout.readyGlowCheckPower == true
	panel.layout.noDesaturation = panel.layout.noDesaturation == true
	panel.layout.hideWhenNoResource = panel.layout.hideWhenNoResource == true
	panel.layout.cdmAuraAlwaysShowMode =
		normalizeCDMAuraAlwaysShowMode(panel.layout.cdmAuraAlwaysShowMode, layoutDefaults.cdmAuraAlwaysShowMode or Helper.PANEL_LAYOUT_DEFAULTS.cdmAuraAlwaysShowMode or "HIDE")
	panel.layout.cdmAuraMissingOnlyMyOwn = panel.layout.cdmAuraMissingOnlyMyOwn == true
	panel.layout.cdmAuraOverlayEnabled = panel.layout.cdmAuraOverlayEnabled == true
	panel.layout.cdmAuraOverlayColor = Helper.NormalizeColor(panel.layout.cdmAuraOverlayColor, layoutDefaults.cdmAuraOverlayColor or Helper.PANEL_LAYOUT_DEFAULTS.cdmAuraOverlayColor)
	panel.layout.activationOverlayGlowColor = Helper.NormalizeColor(
		panel.layout.activationOverlayGlowColor,
		layoutDefaults.activationOverlayGlowColor or panel.layout.readyGlowColor or Helper.PANEL_LAYOUT_DEFAULTS.activationOverlayGlowColor
	)
	panel.layout.cooldownSwipeColor = Helper.NormalizeColor(panel.layout.cooldownSwipeColor, layoutDefaults.cooldownSwipeColor or Helper.PANEL_LAYOUT_DEFAULTS.cooldownSwipeColor)
	panel.layout.showStacks = panel.layout.showStacks == true
	panel.layout.stackColor = Helper.NormalizeColor(panel.layout.stackColor, layoutDefaults.stackColor or Helper.PANEL_LAYOUT_DEFAULTS.stackColor or { 1, 1, 1, 1 })
	panel.layout.showCharges = panel.layout.showCharges == true
	panel.layout.hideChargeCooldownText = panel.layout.hideChargeCooldownText == true
	panel.layout.chargesColor = Helper.NormalizeColor(panel.layout.chargesColor, layoutDefaults.chargesColor or Helper.PANEL_LAYOUT_DEFAULTS.chargesColor or { 1, 1, 1, 1 })
	panel.layout.chargesHideWhenZero = panel.layout.chargesHideWhenZero == true
	panel.layout.showCooldownText = panel.layout.showCooldownText ~= false
	panel.layout.cooldownTextColor = Helper.NormalizeColor(panel.layout.cooldownTextColor, layoutDefaults.cooldownTextColor or Helper.PANEL_LAYOUT_DEFAULTS.cooldownTextColor)
	if
		type(panel.barDurationTextProfile) == "string"
		and panel.barDurationTextProfile ~= ""
		and (type(panel.layout.durationTextProfile) ~= "string" or panel.layout.durationTextProfile == "" or panel.layout.durationTextProfile == Helper.PANEL_LAYOUT_DEFAULTS.durationTextProfile)
	then
		panel.layout.durationTextProfile = panel.barDurationTextProfile
	elseif type(panel.layout.durationTextProfile) ~= "string" or panel.layout.durationTextProfile == "" then
		panel.layout.durationTextProfile = type(panel.barDurationTextProfile) == "string" and panel.barDurationTextProfile
			or layoutDefaults.durationTextProfile
			or Helper.PANEL_LAYOUT_DEFAULTS.durationTextProfile
			or "MINIMAL"
	end
	if panel.layout.cooldownTextFont ~= nil and type(panel.layout.cooldownTextFont) ~= "string" then panel.layout.cooldownTextFont = nil end
	panel.layout.auraOverlayTextSize = Helper.NormalizeAuraOverlayTextSize(panel.layout.auraOverlayTextSize)
	if panel.layout.cooldownTextSize ~= nil then panel.layout.cooldownTextSize = Helper.ClampInt(panel.layout.cooldownTextSize, 6, 64, 12) end
	if panel.layout.cooldownTextStyle ~= nil then
		panel.layout.cooldownTextStyle =
			Helper.NormalizeFontStyleChoice(panel.layout.cooldownTextStyle, layoutDefaults.cooldownTextStyle or Helper.PANEL_LAYOUT_DEFAULTS.cooldownTextStyle or globalFontStyleKey())
	end
	if panel.layout.cooldownTextX ~= nil then panel.layout.cooldownTextX = Helper.ClampInt(panel.layout.cooldownTextX, -Helper.OFFSET_RANGE, Helper.OFFSET_RANGE, 0) end
	if panel.layout.cooldownTextY ~= nil then panel.layout.cooldownTextY = Helper.ClampInt(panel.layout.cooldownTextY, -Helper.OFFSET_RANGE, Helper.OFFSET_RANGE, 0) end
	if type(panel.layout.staticTextFont) ~= "string" then panel.layout.staticTextFont = layoutDefaults.staticTextFont or Helper.PANEL_LAYOUT_DEFAULTS.staticTextFont or "" end
	panel.layout.staticTextSize = Helper.ClampInt(panel.layout.staticTextSize, 6, 64, layoutDefaults.staticTextSize or Helper.PANEL_LAYOUT_DEFAULTS.staticTextSize or 12)
	panel.layout.staticTextStyle = Helper.NormalizeFontStyleChoice(panel.layout.staticTextStyle, layoutDefaults.staticTextStyle or Helper.PANEL_LAYOUT_DEFAULTS.staticTextStyle or globalFontStyleKey())
	panel.layout.staticTextColor = Helper.NormalizeColor(panel.layout.staticTextColor, layoutDefaults.staticTextColor or Helper.PANEL_LAYOUT_DEFAULTS.staticTextColor or { 1, 1, 1, 1 })
	panel.layout.staticTextAnchor = Helper.NormalizeAnchor(panel.layout.staticTextAnchor, layoutDefaults.staticTextAnchor or Helper.PANEL_LAYOUT_DEFAULTS.staticTextAnchor or "CENTER")
	panel.layout.staticTextX = Helper.ClampInt(panel.layout.staticTextX, -Helper.OFFSET_RANGE, Helper.OFFSET_RANGE, layoutDefaults.staticTextX or Helper.PANEL_LAYOUT_DEFAULTS.staticTextX or 0)
	panel.layout.staticTextY = Helper.ClampInt(panel.layout.staticTextY, -Helper.OFFSET_RANGE, Helper.OFFSET_RANGE, layoutDefaults.staticTextY or Helper.PANEL_LAYOUT_DEFAULTS.staticTextY or 0)
	if type(panel.anchor) ~= "table" then panel.anchor = {} end
	local anchor = panel.anchor
	local anchorPoint = Helper.NormalizeAnchor(anchor.point, panel.point)
	anchor.point = Helper.NormalizeAnchor(anchorPoint, "CENTER")
	anchor.relativePoint = Helper.NormalizeAnchor(anchor.relativePoint, anchor.point)
	anchor.x = tonumber(anchor.x)
	if anchor.x == nil then anchor.x = tonumber(panel.x) or 0 end
	anchor.y = tonumber(anchor.y)
	if anchor.y == nil then anchor.y = tonumber(panel.y) or 0 end
	if not anchor.relativeFrame or anchor.relativeFrame == "" then anchor.relativeFrame = "UIParent" end
	if panel.point == nil then panel.point = "CENTER" end
	if panel.x == nil then panel.x = 0 end
	if panel.y == nil then panel.y = 0 end
	panel.point = anchor.point or panel.point
	panel.x = anchor.x or panel.x
	panel.y = anchor.y or panel.y
	if type(panel.entries) ~= "table" then panel.entries = {} end
	if type(panel.order) ~= "table" then panel.order = {} end
	Helper.UpdatePanelEntrySpecFilterState(panel)
	if panel.enabled == nil then panel.enabled = true end
	panel.hideUnavailableEntriesInEditor = panel.hideUnavailableEntriesInEditor == true or nil
		if type(panel.name) ~= "string" or panel.name == "" then panel.name = L["cooldownPanelDefaultName"] end
	if Helper.IsFixedLayout(panel.layout) then
		local maxColumn, maxRow = Helper.EnsureFixedSlotAssignments(panel)
		if panel.layout.fixedGridColumns <= 0 and maxColumn > 0 then panel.layout.fixedGridColumns = math.max(panel.layout.fixedGridColumns, maxColumn) end
		if panel.layout.fixedGridRows <= 0 and maxRow > 0 then panel.layout.fixedGridRows = math.max(panel.layout.fixedGridRows, maxRow) end
	end
	if hadKeybindsEnabled == nil or hadChargesCooldown == nil then
		for _, entry in pairs(panel.entries) do
			if entry then
				if hadKeybindsEnabled == nil and entry.showKeybinds == true then panel.layout.keybindsEnabled = true end
				if hadChargesCooldown == nil and entry.showChargesCooldown == true then panel.layout.showChargesCooldown = true end
				if (hadKeybindsEnabled ~= nil or panel.layout.keybindsEnabled == true) and (hadChargesCooldown ~= nil or panel.layout.showChargesCooldown == true) then break end
			end
		end
	end
end

function Helper.NormalizeSpellIDList(values)
	if type(values) ~= "table" then return nil end
	local normalized, seen
	for i = 1, #values do
		local spellID = tonumber(values[i])
		if spellID and spellID > 0 and spellID == math.floor(spellID) and not (seen and seen[spellID]) then
			seen = seen or {}
			seen[spellID] = true
			normalized = normalized or {}
			normalized[#normalized + 1] = spellID
		end
	end
	if normalized then table.sort(normalized) end
	return normalized
end

-- A zero ID disables the optional learned-talent visibility requirement.
function Helper.IsEntryRequiredTalentKnown(entry)
	if not entry or (entry.type ~= "SPELL" and entry.type ~= "MACRO") then return true end
	local talentID = tonumber(entry.requiredTalentSpellID)
	if not talentID or talentID <= 0 then return true end
	if C_SpellBook and C_SpellBook.IsSpellKnown then
		return C_SpellBook.IsSpellKnown(talentID, Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player or 0) == true
	elseif IsPlayerSpell then
		return IsPlayerSpell(talentID) == true
	elseif IsSpellKnown then
		return IsSpellKnown(talentID) == true
	end
	return false
end

-- Only learned talents change a custom timer. Spellbook visibility alone can
-- include unselected override spells, so use the actual known-spell query.
function Helper.ResolveCustomCooldownTalentDuration(entry, duration)
	if not duration or not entry or entry.customCooldownDurationTalentEnabled ~= true then return duration end
	local talentID = tonumber(entry.customCooldownDurationTalentSpellID)
	local alternate = tonumber(entry.customCooldownDurationTalentDuration)
	if not talentID or talentID <= 0 or not alternate or alternate <= 0 then return duration end
	local known = false
	if C_SpellBook and C_SpellBook.IsSpellKnown then
		known = C_SpellBook.IsSpellKnown(talentID, Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player or 0)
	elseif IsPlayerSpell then
		known = IsPlayerSpell(talentID)
	elseif IsSpellKnown then
		known = IsSpellKnown(talentID)
	end
	return known and math.min(alternate, Helper.CUSTOM_COOLDOWN_DURATION_MAX or 300) or duration
end

function Helper.NormalizeEntry(entry, defaults)
	if type(entry) ~= "table" then return end
	local auraPresets = CooldownPanels and CooldownPanels.AuraPresets
	if auraPresets and auraPresets.NormalizeGroupedSpellEntry then auraPresets:NormalizeGroupedSpellEntry(entry) end
	if entry.requiredTalentSpellID == nil then
		local presets = CooldownPanels and CooldownPanels.AuraPresets
		entry.requiredTalentSpellID = presets and presets.GetLegacyRequiredTalentSpellID and presets:GetLegacyRequiredTalentSpellID(entry) or 0
	end
	entry.requiredTalentSpellID = Helper.ClampInt(entry.requiredTalentSpellID, 0, 2147483647, 0)
	local hadCDMAuraOverlayUnit = entry.cdmAuraOverlayUnit ~= nil
	local legacyCDMAuraOverlayTrackTarget = entry.cdmAuraOverlayTrackTarget == true
	local hadShowCharges = entry.showCharges ~= nil
	local hadShowStacks = entry.showStacks ~= nil
	local hadShowChargesUseGlobal = entry.showChargesUseGlobal ~= nil
	local hadShowStacksUseGlobal = entry.showStacksUseGlobal ~= nil
	local hadShowCooldownTextUseGlobal = entry.showCooldownTextUseGlobal ~= nil
	local hadCDMAuraOverlayColorUseGlobal = entry.cdmAuraOverlayColorUseGlobal ~= nil
	local hadCDMAuraOverlayEnabledUseGlobal = entry.cdmAuraOverlayEnabledUseGlobal ~= nil
	local hadCustomCDMAuraOverlayColor = entry.activationOverlayColor ~= nil or entry.cdmAuraOverlayColor ~= nil
	local hadActivationOverlayBehaviorUseGlobal = entry.activationOverlayBehaviorUseGlobal ~= nil
	local hadActivationOverlayReverse = entry.activationOverlayReverse ~= nil
	local hadActivationOverlayOnly = entry.activationOverlayOnly ~= nil
	local hadActivationOverlayGlow = entry.activationOverlayGlow ~= nil
	local hadGlowReadyUseGlobal = entry.glowReadyUseGlobal ~= nil
	local hadGlowUseGlobal = entry.glowUseGlobal ~= nil
	local hadReadyGlowCheckPowerUseGlobal = entry.readyGlowCheckPowerUseGlobal ~= nil
	if entry.activationOverlayColor == nil and entry.cdmAuraOverlayColor ~= nil then entry.activationOverlayColor = entry.cdmAuraOverlayColor end
	-- Adopt the talent rule once for existing unmodified convenience entries.
	-- Explicit false (including a tab reset) must remain a user opt-out.
	if entry.customCooldownDurationTalentEnabled == nil then
		local presets = CooldownPanels and CooldownPanels.AuraPresets
		local rule = presets and presets.GetLegacyCustomDurationTalentRule and presets:GetLegacyCustomDurationTalentRule(entry)
		entry.customCooldownDurationTalentEnabled = rule ~= nil
		if rule then
			entry.customCooldownDurationTalentSpellID = rule.spellID
			entry.customCooldownDurationTalentDuration = rule.duration
		end
	end
	defaults = defaults or {}
	local entryDefaults = defaults.entry or {}
	for key, value in pairs(entryDefaults) do
		if entry[key] == nil then entry[key] = value end
	end
	for key, value in pairs(Helper.ENTRY_DEFAULTS) do
		if entry[key] == nil then entry[key] = value end
	end
	if entry.alwaysShow == nil then entry.alwaysShow = true end
	if entry.showCooldown == nil then entry.showCooldown = true end
	if not hadShowCooldownTextUseGlobal or type(entry.showCooldownTextUseGlobal) ~= "boolean" then entry.showCooldownTextUseGlobal = entry.showCooldownText ~= false end
	Helper.NormalizeHeroSpecFilter(entry)
	if CooldownPanels.NormalizeEntryEquipmentSetFilter then CooldownPanels:NormalizeEntryEquipmentSetFilter(entry) end
	if type(entry.stanceFilter) ~= "string" or entry.stanceFilter == "" or entry.stanceFilter == "__all" then entry.stanceFilter = nil end
	if type(entry.specFilter) == "table" then
		local cleanedSpecFilter
		for specId, enabled in pairs(entry.specFilter) do
			local normalizedSpecId = tonumber(specId)
			if normalizedSpecId and normalizedSpecId > 0 and enabled == true then
				cleanedSpecFilter = cleanedSpecFilter or {}
				cleanedSpecFilter[normalizedSpecId] = true
			end
		end
		entry.specFilter = cleanedSpecFilter
	else
		entry.specFilter = nil
	end
	if entry.type == "ITEM" and entry.showItemCount == nil then entry.showItemCount = true end
	if entry.type == "SPELL" then
		entry.cdmAuraOverlaySpellIDs = Helper.NormalizeSpellIDList(entry.cdmAuraOverlaySpellIDs)
		entry.cdmAuraOverlayUnit = Helper.NormalizeAuraUnit(hadCDMAuraOverlayUnit and entry.cdmAuraOverlayUnit or legacyCDMAuraOverlayTrackTarget and "target" or "player")
		entry.cdmAuraOverlayTrackTarget = nil
		entry.cdmAuraOverlayTargetPlayerOnly = entry.cdmAuraOverlayTargetPlayerOnly ~= false
		if not hadCDMAuraOverlayEnabledUseGlobal then
			entry.cdmAuraOverlayEnabledUseGlobal = entry.cdmAuraOverlayEnabled ~= true
		elseif type(entry.cdmAuraOverlayEnabledUseGlobal) ~= "boolean" then
			entry.cdmAuraOverlayEnabledUseGlobal = Helper.ENTRY_DEFAULTS.cdmAuraOverlayEnabledUseGlobal
		end
		if type(entry.cdmAuraOverlayHideIcon) ~= "boolean" then entry.cdmAuraOverlayHideIcon = Helper.ENTRY_DEFAULTS.cdmAuraOverlayHideIcon end
		if not hadShowCharges then entry.showCharges = spellHasCharges(entry.spellID) end
		if not hadShowStacks then entry.showStacks = false end
		if hadShowCharges and not hadShowChargesUseGlobal then entry.showChargesUseGlobal = false end
		if hadShowStacks and not hadShowStacksUseGlobal then entry.showStacksUseGlobal = false end
	elseif entry.type == "CDM_AURA" then
		entry.cdmAuraOverlaySpellIDs = Helper.NormalizeSpellIDList(entry.cdmAuraOverlaySpellIDs)
		if hadShowStacks and not hadShowStacksUseGlobal then entry.showStacksUseGlobal = false end
		local cdmAuras = CooldownPanels and CooldownPanels.CDMAuras
		if cdmAuras and cdmAuras.NormalizeEntry then cdmAuras:NormalizeEntry(entry, defaults) end
	elseif entry.type == "MACRO" then
		entry.macroID = tonumber(entry.macroID)
		if type(entry.macroName) == "string" and strtrim then entry.macroName = strtrim(entry.macroName) end
		if type(entry.macroName) ~= "string" or entry.macroName == "" then entry.macroName = nil end
	elseif entry.type == "STANCE" then
		if CooldownPanels and CooldownPanels.NormalizeStanceEntry then CooldownPanels:NormalizeStanceEntry(entry) end
		entry.showWhenMissing = entry.showWhenMissing == true
	elseif entry.type == "SLOT" then
		if hadShowStacks and not hadShowStacksUseGlobal then entry.showStacksUseGlobal = false end
	end
	if entry.type ~= "SPELL" then
		if entry.type ~= "CDM_AURA" then entry.cdmAuraOverlaySpellIDs = nil end
		entry.cdmAuraOverlayEnabledUseGlobal = true
		entry.cdmAuraOverlayHideIcon = false
		entry.cdmAuraOverlayUnit = nil
		entry.cdmAuraOverlayTrackTarget = nil
		entry.cdmAuraOverlayTargetPlayerOnly = nil
	end
	entry.glowDuration = 0
	local hasLegacySharedProcGlowVisual = entry.type == "SPELL" and (entry.glowStyle ~= nil or entry.glowInset ~= nil)
	if hasLegacySharedProcGlowVisual then
		if entry.procGlowStyle == nil then entry.procGlowStyle = entry.glowStyle end
		if entry.procGlowInset == nil then entry.procGlowInset = entry.glowInset end
	end
	if entry.glowStyle ~= nil then entry.glowStyle = Helper.NormalizeGlowStyle(entry.glowStyle, nil) end
	if entry.pandemicGlowStyle ~= nil then entry.pandemicGlowStyle = Helper.NormalizeGlowStyle(entry.pandemicGlowStyle, nil) end
	if entry.procGlowStyle ~= nil then entry.procGlowStyle = Helper.NormalizeGlowStyle(entry.procGlowStyle, nil) end
	if entry.customCooldownDurationGlowStyle ~= nil then entry.customCooldownDurationGlowStyle = Helper.NormalizeGlowStyle(entry.customCooldownDurationGlowStyle, nil) end
	if entry.glowInset ~= nil then entry.glowInset = Helper.NormalizeGlowInset(entry.glowInset, nil) end
	if entry.pandemicGlowInset ~= nil then entry.pandemicGlowInset = Helper.NormalizeGlowInset(entry.pandemicGlowInset, nil) end
	if entry.procGlowInset ~= nil then entry.procGlowInset = Helper.NormalizeGlowInset(entry.procGlowInset, nil) end
	if entry.glowPixelBorder ~= nil then entry.glowPixelBorder = entry.glowPixelBorder == true end
	if entry.glowPixelCount ~= nil then entry.glowPixelCount = Helper.NormalizeGlowPixelCount(entry.glowPixelCount, nil) end
	if entry.glowPixelSpeed ~= nil then entry.glowPixelSpeed = Helper.NormalizeGlowPixelSpeed(entry.glowPixelSpeed, nil) end
	if entry.glowPixelThickness ~= nil then entry.glowPixelThickness = Helper.NormalizeGlowPixelThickness(entry.glowPixelThickness, nil) end
	if type(entry.pandemicGlow) ~= "boolean" then entry.pandemicGlow = Helper.ENTRY_DEFAULTS.pandemicGlow end
	if type(entry.auraDurationThresholdShowEnabled) ~= "boolean" then entry.auraDurationThresholdShowEnabled = Helper.ENTRY_DEFAULTS.auraDurationThresholdShowEnabled end
	if type(entry.auraDurationThresholdGlowEnabled) ~= "boolean" then entry.auraDurationThresholdGlowEnabled = Helper.ENTRY_DEFAULTS.auraDurationThresholdGlowEnabled end
	if type(entry.auraDurationThresholdAsSeconds) ~= "boolean" then entry.auraDurationThresholdAsSeconds = Helper.ENTRY_DEFAULTS.auraDurationThresholdAsSeconds end
	entry.auraDurationThresholdMaxDuration = Helper.ClampInt(entry.auraDurationThresholdMaxDuration, 1, 3600, Helper.ENTRY_DEFAULTS.auraDurationThresholdMaxDuration)
	entry.auraDurationThresholdValue = Helper.ClampInt(
		entry.auraDurationThresholdValue,
		1,
		entry.auraDurationThresholdAsSeconds and 3600 or 100,
		Helper.ENTRY_DEFAULTS.auraDurationThresholdValue
	)
	entry.auraDurationThresholdGlowStyle = Helper.NormalizeAuraThresholdGlowStyle(entry.auraDurationThresholdGlowStyle, Helper.ENTRY_DEFAULTS.auraDurationThresholdGlowStyle)
	entry.auraDurationThresholdGlowColor = Helper.NormalizeColor(entry.auraDurationThresholdGlowColor, Helper.ENTRY_DEFAULTS.auraDurationThresholdGlowColor)
	if type(entry.hideIcon) ~= "boolean" then entry.hideIcon = Helper.ENTRY_DEFAULTS.hideIcon end
	entry.customIconID = nil
	if type(entry.iconSizeUseGlobal) ~= "boolean" then entry.iconSizeUseGlobal = true end
	entry.iconSize = Helper.ClampInt(entry.iconSize, 12, 128, Helper.ENTRY_DEFAULTS.iconSize or Helper.PANEL_LAYOUT_DEFAULTS.iconSize or 36)
	entry.iconSizeSeparate = entry.iconSizeSeparate == true
	if entry.iconSizeSeparate or entry.iconWidth ~= nil then entry.iconWidth = Helper.ClampInt(entry.iconWidth, 12, 128, entry.iconSize or Helper.ENTRY_DEFAULTS.iconWidth or Helper.PANEL_LAYOUT_DEFAULTS.iconWidth or 36) end
	if entry.iconSizeSeparate or entry.iconHeight ~= nil then entry.iconHeight = Helper.ClampInt(entry.iconHeight, 12, 128, entry.iconSize or Helper.ENTRY_DEFAULTS.iconHeight or Helper.PANEL_LAYOUT_DEFAULTS.iconHeight or 36) end
	entry.iconOffsetX = Helper.ClampInt(entry.iconOffsetX, -Helper.OFFSET_RANGE, Helper.OFFSET_RANGE, Helper.ENTRY_DEFAULTS.iconOffsetX or 0)
	entry.iconOffsetY = Helper.ClampInt(entry.iconOffsetY, -Helper.OFFSET_RANGE, Helper.OFFSET_RANGE, Helper.ENTRY_DEFAULTS.iconOffsetY or 0)
	if type(entry.showIconTextureUseGlobal) ~= "boolean" then entry.showIconTextureUseGlobal = true end
	if type(entry.showStacksUseGlobal) ~= "boolean" then entry.showStacksUseGlobal = true end
	if type(entry.showChargesUseGlobal) ~= "boolean" then entry.showChargesUseGlobal = true end
	if type(entry.stackStyleUseGlobal) ~= "boolean" then entry.stackStyleUseGlobal = true end
	entry.stackAnchor = Helper.NormalizeAnchor(entry.stackAnchor, Helper.ENTRY_DEFAULTS.stackAnchor or Helper.PANEL_LAYOUT_DEFAULTS.stackAnchor or "BOTTOMRIGHT")
	entry.stackX = Helper.ClampInt(entry.stackX, -Helper.OFFSET_RANGE, Helper.OFFSET_RANGE, Helper.ENTRY_DEFAULTS.stackX or 0)
	entry.stackY = Helper.ClampInt(entry.stackY, -Helper.OFFSET_RANGE, Helper.OFFSET_RANGE, Helper.ENTRY_DEFAULTS.stackY or 0)
	if type(entry.stackFont) ~= "string" then entry.stackFont = Helper.ENTRY_DEFAULTS.stackFont or "" end
	entry.stackFontSize = Helper.ClampInt(entry.stackFontSize, 6, 64, Helper.ENTRY_DEFAULTS.stackFontSize or Helper.PANEL_LAYOUT_DEFAULTS.stackFontSize or 12)
	entry.stackFontStyle = Helper.NormalizeFontStyleChoice(entry.stackFontStyle, Helper.ENTRY_DEFAULTS.stackFontStyle or Helper.PANEL_LAYOUT_DEFAULTS.stackFontStyle or globalFontStyleKey())
	entry.stackColor = Helper.NormalizeColor(entry.stackColor, Helper.ENTRY_DEFAULTS.stackColor or Helper.PANEL_LAYOUT_DEFAULTS.stackColor or { 1, 1, 1, 1 })
	if type(entry.chargesStyleUseGlobal) ~= "boolean" then entry.chargesStyleUseGlobal = true end
	entry.chargesAnchor = Helper.NormalizeAnchor(entry.chargesAnchor, Helper.ENTRY_DEFAULTS.chargesAnchor or Helper.PANEL_LAYOUT_DEFAULTS.chargesAnchor or "TOP")
	entry.chargesX = Helper.ClampInt(entry.chargesX, -Helper.OFFSET_RANGE, Helper.OFFSET_RANGE, Helper.ENTRY_DEFAULTS.chargesX or 0)
	entry.chargesY = Helper.ClampInt(entry.chargesY, -Helper.OFFSET_RANGE, Helper.OFFSET_RANGE, Helper.ENTRY_DEFAULTS.chargesY or 0)
	if type(entry.chargesFont) ~= "string" then entry.chargesFont = Helper.ENTRY_DEFAULTS.chargesFont or "" end
	entry.chargesFontSize = Helper.ClampInt(entry.chargesFontSize, 6, 64, Helper.ENTRY_DEFAULTS.chargesFontSize or Helper.PANEL_LAYOUT_DEFAULTS.chargesFontSize or 12)
	entry.chargesFontStyle = Helper.NormalizeFontStyleChoice(entry.chargesFontStyle, Helper.ENTRY_DEFAULTS.chargesFontStyle or Helper.PANEL_LAYOUT_DEFAULTS.chargesFontStyle or globalFontStyleKey())
	entry.chargesColor = Helper.NormalizeColor(entry.chargesColor, Helper.ENTRY_DEFAULTS.chargesColor or Helper.PANEL_LAYOUT_DEFAULTS.chargesColor or { 1, 1, 1, 1 })
	if type(entry.cooldownVisualsUseGlobal) ~= "boolean" then entry.cooldownVisualsUseGlobal = true end
	if type(entry.cooldownVisibilityUseGlobal) ~= "boolean" then entry.cooldownVisibilityUseGlobal = Helper.ENTRY_DEFAULTS.cooldownVisibilityUseGlobal end
	if type(entry.hideOnCooldown) ~= "boolean" then entry.hideOnCooldown = Helper.ENTRY_DEFAULTS.hideOnCooldown end
	if type(entry.showOnCooldown) ~= "boolean" then entry.showOnCooldown = Helper.ENTRY_DEFAULTS.showOnCooldown end
	if entry.showOnCooldown == true then entry.hideOnCooldown = false end
	if type(entry.showChargesCooldown) ~= "boolean" then entry.showChargesCooldown = Helper.ENTRY_DEFAULTS.showChargesCooldown end
	if type(entry.hideChargeCooldownText) ~= "boolean" then entry.hideChargeCooldownText = Helper.ENTRY_DEFAULTS.hideChargeCooldownText end
	if type(entry.cooldownDrawEdge) ~= "boolean" then entry.cooldownDrawEdge = Helper.ENTRY_DEFAULTS.cooldownDrawEdge end
	if type(entry.cooldownDrawBling) ~= "boolean" then entry.cooldownDrawBling = Helper.ENTRY_DEFAULTS.cooldownDrawBling end
	if type(entry.cooldownDrawSwipe) ~= "boolean" then entry.cooldownDrawSwipe = Helper.ENTRY_DEFAULTS.cooldownDrawSwipe end
	entry.cooldownSwipeColor = Helper.NormalizeColor(entry.cooldownSwipeColor, Helper.ENTRY_DEFAULTS.cooldownSwipeColor or Helper.PANEL_LAYOUT_DEFAULTS.cooldownSwipeColor)
	if type(entry.cooldownGcdDrawEdge) ~= "boolean" then entry.cooldownGcdDrawEdge = Helper.ENTRY_DEFAULTS.cooldownGcdDrawEdge end
	if type(entry.cooldownGcdDrawBling) ~= "boolean" then entry.cooldownGcdDrawBling = Helper.ENTRY_DEFAULTS.cooldownGcdDrawBling end
	if type(entry.cooldownGcdDrawSwipe) ~= "boolean" then entry.cooldownGcdDrawSwipe = Helper.ENTRY_DEFAULTS.cooldownGcdDrawSwipe end
	if entry.type == "CDM_AURA" or entry.type == "STANCE" then
		entry.cdmAuraOverlayEnabled = false
		entry.cdmAuraOverlayEnabledUseGlobal = true
		entry.cdmAuraOverlayHideIcon = false
		entry.cdmAuraOverlayColorUseGlobal = true
		entry.cdmAuraOverlayReverse = Helper.ENTRY_DEFAULTS.cdmAuraOverlayReverse
		entry.cdmAuraOverlayColor = Helper.NormalizeColor(entry.cdmAuraOverlayColor, Helper.ENTRY_DEFAULTS.cdmAuraOverlayColor)
		entry.activationOverlayReverse = Helper.ENTRY_DEFAULTS.activationOverlayReverse
		entry.activationOverlayBehaviorUseGlobal = true
		entry.activationOverlayColor = Helper.NormalizeColor(entry.activationOverlayColor, Helper.ENTRY_DEFAULTS.activationOverlayColor)
		entry.activationOverlayDesaturate = false
		entry.activationOverlayOnly = false
		entry.activationOverlayGlow = false
		entry.activationOverlayGlowColor = Helper.NormalizeColor(entry.activationOverlayGlowColor, Helper.ENTRY_DEFAULTS.activationOverlayGlowColor)
		entry.autoCooldownDurationEnabled = false
		entry.customCooldownDurationEnabled = false
		entry.customCooldownDurationTalentEnabled = false
		entry.customCooldownDuration = Helper.ENTRY_DEFAULTS.customCooldownDuration
	else
		if type(entry.cdmAuraOverlayEnabled) ~= "boolean" then entry.cdmAuraOverlayEnabled = Helper.ENTRY_DEFAULTS.cdmAuraOverlayEnabled end
		if not hadCDMAuraOverlayColorUseGlobal then
			if hadCustomCDMAuraOverlayColor then
				entry.cdmAuraOverlayColorUseGlobal = false
			else
				entry.cdmAuraOverlayColorUseGlobal = Helper.ENTRY_DEFAULTS.cdmAuraOverlayColorUseGlobal
			end
		elseif type(entry.cdmAuraOverlayColorUseGlobal) ~= "boolean" then
			entry.cdmAuraOverlayColorUseGlobal = Helper.ENTRY_DEFAULTS.cdmAuraOverlayColorUseGlobal
		end
		if type(entry.cdmAuraOverlayReverse) ~= "boolean" then entry.cdmAuraOverlayReverse = Helper.ENTRY_DEFAULTS.cdmAuraOverlayReverse end
		entry.cdmAuraOverlayColor = Helper.NormalizeColor(entry.cdmAuraOverlayColor, Helper.ENTRY_DEFAULTS.cdmAuraOverlayColor)
		if type(entry.activationOverlayReverse) ~= "boolean" then entry.activationOverlayReverse = entry.cdmAuraOverlayReverse ~= false end
		if entry.activationOverlayColor == nil then entry.activationOverlayColor = entry.cdmAuraOverlayColor end
		entry.activationOverlayColor = Helper.NormalizeColor(entry.activationOverlayColor, Helper.ENTRY_DEFAULTS.activationOverlayColor)
		if type(entry.activationOverlayDesaturate) ~= "boolean" then entry.activationOverlayDesaturate = Helper.ENTRY_DEFAULTS.activationOverlayDesaturate end
		if type(entry.activationOverlayOnly) ~= "boolean" then entry.activationOverlayOnly = Helper.ENTRY_DEFAULTS.activationOverlayOnly end
		if type(entry.activationOverlayGlow) ~= "boolean" then entry.activationOverlayGlow = Helper.ENTRY_DEFAULTS.activationOverlayGlow end
		entry.activationOverlayGlowColor = Helper.NormalizeColor(entry.activationOverlayGlowColor, Helper.ENTRY_DEFAULTS.activationOverlayGlowColor)
		if not hadActivationOverlayBehaviorUseGlobal then
			local hasLegacyActivationOverride = (hadActivationOverlayReverse and entry.activationOverlayReverse == false)
				or (hadActivationOverlayOnly and entry.activationOverlayOnly == true)
				or (hadActivationOverlayGlow and entry.activationOverlayGlow == true)
			entry.activationOverlayBehaviorUseGlobal = not hasLegacyActivationOverride
		elseif type(entry.activationOverlayBehaviorUseGlobal) ~= "boolean" then
			entry.activationOverlayBehaviorUseGlobal = Helper.ENTRY_DEFAULTS.activationOverlayBehaviorUseGlobal
		end
		if entry.cdmAuraOverlayColorUseGlobal == false then
			if not hadActivationOverlayBehaviorUseGlobal then entry.activationOverlayBehaviorUseGlobal = false end
			entry.cdmAuraOverlayColorUseGlobal = true
		end
		if entry.type ~= "SPELL" then entry.cdmAuraOverlayEnabled = false end
		if type(entry.autoCooldownDurationEnabled) ~= "boolean" then entry.autoCooldownDurationEnabled = Helper.ENTRY_DEFAULTS.autoCooldownDurationEnabled end
		if entry.type ~= "SPELL" and entry.type ~= "ITEM" and entry.type ~= "SLOT" and entry.type ~= "MACRO" then entry.autoCooldownDurationEnabled = false end
		if type(entry.customCooldownDurationEnabled) ~= "boolean" then entry.customCooldownDurationEnabled = Helper.ENTRY_DEFAULTS.customCooldownDurationEnabled end
		entry.customCooldownDuration = Helper.ClampNumber(entry.customCooldownDuration, 0, Helper.CUSTOM_COOLDOWN_DURATION_MAX or 300, Helper.ENTRY_DEFAULTS.customCooldownDuration or 0)
		entry.customCooldownDurationTalentEnabled = entry.customCooldownDurationTalentEnabled == true
		entry.customCooldownDurationTalentSpellID = Helper.ClampInt(entry.customCooldownDurationTalentSpellID, 0, 2147483647, 0)
		entry.customCooldownDurationTalentDuration = Helper.ClampNumber(entry.customCooldownDurationTalentDuration, 0, Helper.CUSTOM_COOLDOWN_DURATION_MAX or 300, 0)
		entry.customCooldownDurationGlowThreshold = Helper.ClampNumber(
			entry.customCooldownDurationGlowThreshold,
			0,
			Helper.CUSTOM_COOLDOWN_DURATION_MAX or 300,
			Helper.ENTRY_DEFAULTS.customCooldownDurationGlowThreshold or 0
		)
		if not (entry.customCooldownDuration and entry.customCooldownDuration > 0) then entry.customCooldownDurationEnabled = false end
	end
	if type(entry.cooldownTextUseGlobal) ~= "boolean" then entry.cooldownTextUseGlobal = true end
	if type(entry.noDesaturationUseGlobal) ~= "boolean" then entry.noDesaturationUseGlobal = true end
	if type(entry.noDesaturation) ~= "boolean" then entry.noDesaturation = Helper.ENTRY_DEFAULTS.noDesaturation end
	if type(entry.checkPowerUseGlobal) ~= "boolean" then entry.checkPowerUseGlobal = Helper.ENTRY_DEFAULTS.checkPowerUseGlobal end
	if type(entry.checkPower) ~= "boolean" then entry.checkPower = Helper.ENTRY_DEFAULTS.checkPower end
	if type(entry.hideWhenNoResourceUseGlobal) ~= "boolean" then entry.hideWhenNoResourceUseGlobal = Helper.ENTRY_DEFAULTS.hideWhenNoResourceUseGlobal end
	if type(entry.hideWhenNoResource) ~= "boolean" then entry.hideWhenNoResource = Helper.ENTRY_DEFAULTS.hideWhenNoResource end
	if type(entry.currentActionGlow) ~= "boolean" then entry.currentActionGlow = Helper.ENTRY_DEFAULTS.currentActionGlow end
	if type(entry.readyGlowCheckPower) ~= "boolean" then entry.readyGlowCheckPower = Helper.ENTRY_DEFAULTS.readyGlowCheckPower end
	if not hadReadyGlowCheckPowerUseGlobal then
		entry.readyGlowCheckPowerUseGlobal = entry.readyGlowCheckPower ~= true
	elseif type(entry.readyGlowCheckPowerUseGlobal) ~= "boolean" then
		entry.readyGlowCheckPowerUseGlobal = Helper.ENTRY_DEFAULTS.readyGlowCheckPowerUseGlobal
	end
	if not hadGlowReadyUseGlobal then
		entry.glowReadyUseGlobal = entry.glowReady ~= true
	elseif type(entry.glowReadyUseGlobal) ~= "boolean" then
		entry.glowReadyUseGlobal = Helper.ENTRY_DEFAULTS.glowReadyUseGlobal
	end
	if type(entry.interruptGlow) ~= "boolean" then entry.interruptGlow = Helper.ENTRY_DEFAULTS.interruptGlow end
	if type(entry.procGlowEnabled) ~= "boolean" then entry.procGlowEnabled = Helper.ENTRY_DEFAULTS.procGlowEnabled end
	if type(entry.procGlowUseGlobal) ~= "boolean" then
		entry.procGlowUseGlobal = (hasLegacySharedProcGlowVisual or entry.procGlowStyle ~= nil or entry.procGlowInset ~= nil or entry.procGlowEnabled ~= Helper.ENTRY_DEFAULTS.procGlowEnabled)
				and false
			or Helper.ENTRY_DEFAULTS.procGlowUseGlobal
	end
	if not hadGlowUseGlobal then
		entry.glowUseGlobal = entry.glowDuration == (Helper.ENTRY_DEFAULTS.glowDuration or 0)
			and entry.glowColor == nil
			and entry.glowStyle == nil
			and entry.glowInset == nil
			and entry.pandemicGlowColor == nil
			and entry.pandemicGlowStyle == nil
			and entry.pandemicGlowInset == nil
			and entry.glowPixelBorder == nil
			and entry.glowPixelCount == nil
			and entry.glowPixelSpeed == nil
			and entry.glowPixelThickness == nil
	elseif type(entry.glowUseGlobal) ~= "boolean" then
		entry.glowUseGlobal = Helper.ENTRY_DEFAULTS.glowUseGlobal
	end
	local glowUsesGlobal = entry.glowReadyUseGlobal ~= false and entry.glowUseGlobal ~= false
	entry.glowReadyUseGlobal = glowUsesGlobal
	entry.glowUseGlobal = glowUsesGlobal
	if type(entry.auraAppliedSound) ~= "boolean" then entry.auraAppliedSound = Helper.ENTRY_DEFAULTS.auraAppliedSound end
	if (type(entry.auraAppliedSoundFile) ~= "string" and type(entry.auraAppliedSoundFile) ~= "number") or entry.auraAppliedSoundFile == "" then
		entry.auraAppliedSoundFile = Helper.ENTRY_DEFAULTS.auraAppliedSoundFile
	end
	if type(entry.auraApplicationsIncreasedSound) ~= "boolean" then
		entry.auraApplicationsIncreasedSound = Helper.ENTRY_DEFAULTS.auraApplicationsIncreasedSound
	end
	if (type(entry.auraApplicationsIncreasedSoundFile) ~= "string" and type(entry.auraApplicationsIncreasedSoundFile) ~= "number") or entry.auraApplicationsIncreasedSoundFile == "" then
		entry.auraApplicationsIncreasedSoundFile = Helper.ENTRY_DEFAULTS.auraApplicationsIncreasedSoundFile
	end
	if type(entry.auraRemovedSound) ~= "boolean" then entry.auraRemovedSound = Helper.ENTRY_DEFAULTS.auraRemovedSound end
	if (type(entry.auraRemovedSoundFile) ~= "string" and type(entry.auraRemovedSoundFile) ~= "number") or entry.auraRemovedSoundFile == "" then
		entry.auraRemovedSoundFile = Helper.ENTRY_DEFAULTS.auraRemovedSoundFile
	end
	if type(entry.soundReady) ~= "boolean" then entry.soundReady = Helper.ENTRY_DEFAULTS.soundReady end
	if type(entry.soundReadyFile) ~= "string" or entry.soundReadyFile == "" then entry.soundReadyFile = Helper.ENTRY_DEFAULTS.soundReadyFile end
	if type(entry.staticText) ~= "string" then entry.staticText = Helper.ENTRY_DEFAULTS.staticText end
	if type(entry.staticTextShowOnCooldown) ~= "boolean" then entry.staticTextShowOnCooldown = Helper.ENTRY_DEFAULTS.staticTextShowOnCooldown end
	if type(entry.staticTextUseGlobal) ~= "boolean" then
		local defaultStaticColor = Helper.ENTRY_DEFAULTS.staticTextColor or { 1, 1, 1, 1 }
		local currentStaticColor = Helper.NormalizeColor(entry.staticTextColor, defaultStaticColor)
		local normalizedDefaultStaticColor = Helper.NormalizeColor(defaultStaticColor, defaultStaticColor)
		local usesDefaultStaticStyle = (type(entry.staticTextFont) ~= "string" or entry.staticTextFont == "")
			and Helper.ClampInt(entry.staticTextSize, 6, 64, Helper.ENTRY_DEFAULTS.staticTextSize or 12) == (Helper.ENTRY_DEFAULTS.staticTextSize or 12)
			and Helper.NormalizeFontStyleChoice(entry.staticTextStyle, Helper.ENTRY_DEFAULTS.staticTextStyle or globalFontStyleKey())
				== (Helper.ENTRY_DEFAULTS.staticTextStyle or globalFontStyleKey())
			and currentStaticColor[1] == normalizedDefaultStaticColor[1]
			and currentStaticColor[2] == normalizedDefaultStaticColor[2]
			and currentStaticColor[3] == normalizedDefaultStaticColor[3]
			and currentStaticColor[4] == normalizedDefaultStaticColor[4]
			and Helper.NormalizeAnchor(entry.staticTextAnchor, Helper.ENTRY_DEFAULTS.staticTextAnchor or "CENTER") == (Helper.ENTRY_DEFAULTS.staticTextAnchor or "CENTER")
			and Helper.ClampInt(entry.staticTextX, -Helper.OFFSET_RANGE, Helper.OFFSET_RANGE, Helper.ENTRY_DEFAULTS.staticTextX or 0) == (Helper.ENTRY_DEFAULTS.staticTextX or 0)
			and Helper.ClampInt(entry.staticTextY, -Helper.OFFSET_RANGE, Helper.OFFSET_RANGE, Helper.ENTRY_DEFAULTS.staticTextY or 0) == (Helper.ENTRY_DEFAULTS.staticTextY or 0)
		entry.staticTextUseGlobal = usesDefaultStaticStyle
	end
	if type(entry.staticTextFont) ~= "string" then entry.staticTextFont = Helper.ENTRY_DEFAULTS.staticTextFont end
	entry.staticTextSize = Helper.ClampInt(entry.staticTextSize, 6, 64, Helper.ENTRY_DEFAULTS.staticTextSize or 12)
	entry.staticTextStyle = Helper.NormalizeFontStyleChoice(
		entry.staticTextStyle,
		Helper.ENTRY_DEFAULTS.staticTextStyle or Helper.PANEL_LAYOUT_DEFAULTS.staticTextStyle or globalFontStyleKey()
	)
	entry.staticTextColor = Helper.NormalizeColor(entry.staticTextColor, Helper.ENTRY_DEFAULTS.staticTextColor or { 1, 1, 1, 1 })
	entry.staticTextAnchor = Helper.NormalizeAnchor(entry.staticTextAnchor, Helper.ENTRY_DEFAULTS.staticTextAnchor or "CENTER")
	entry.staticTextX = Helper.ClampInt(entry.staticTextX, -Helper.OFFSET_RANGE, Helper.OFFSET_RANGE, Helper.ENTRY_DEFAULTS.staticTextX or 0)
	entry.staticTextY = Helper.ClampInt(entry.staticTextY, -Helper.OFFSET_RANGE, Helper.OFFSET_RANGE, Helper.ENTRY_DEFAULTS.staticTextY or 0)
	entry.stateTextureInput = Helper.NormalizeTextureInput(entry.stateTextureInput)
	entry.stateTextureScale = Helper.ClampNumber(entry.stateTextureScale, 0.1, 8, Helper.ENTRY_DEFAULTS.stateTextureScale or 1)
	entry.stateTextureWidth = Helper.ClampNumber(entry.stateTextureWidth, 0.1, 8, Helper.ENTRY_DEFAULTS.stateTextureWidth or 1)
	entry.stateTextureHeight = Helper.ClampNumber(entry.stateTextureHeight, 0.1, 8, Helper.ENTRY_DEFAULTS.stateTextureHeight or 1)
	entry.stateTextureAngle = Helper.ClampNumber(entry.stateTextureAngle, 0, 360, Helper.ENTRY_DEFAULTS.stateTextureAngle or 0)
	entry.stateTextureDouble = entry.stateTextureDouble == true
	entry.stateTextureMirror = entry.stateTextureMirror == true
	if type(entry.stateTextureMirrorSecond) ~= "boolean" then entry.stateTextureMirrorSecond = Helper.ENTRY_DEFAULTS.stateTextureMirrorSecond == true end
	entry.stateTextureMirrorVertical = entry.stateTextureMirrorVertical == true
	if type(entry.stateTextureMirrorVerticalSecond) ~= "boolean" then entry.stateTextureMirrorVerticalSecond = Helper.ENTRY_DEFAULTS.stateTextureMirrorVerticalSecond == true end
	entry.stateTextureSpacingX = Helper.ClampInt(entry.stateTextureSpacingX, 0, Helper.STATE_TEXTURE_SPACING_RANGE or 2000, Helper.ENTRY_DEFAULTS.stateTextureSpacingX or 0)
	entry.stateTextureSpacingY = Helper.ClampInt(entry.stateTextureSpacingY, 0, Helper.STATE_TEXTURE_SPACING_RANGE or 2000, Helper.ENTRY_DEFAULTS.stateTextureSpacingY or 0)
	if entry.stateTextureInput == "" then
		entry.stateTextureType = nil
		entry.stateTextureAtlas = nil
		entry.stateTextureFileID = nil
	else
		local resolvedType, resolvedValue = Helper.ResolveTextureInput(entry.stateTextureInput)
		if resolvedType == "ATLAS" then
			entry.stateTextureType = "ATLAS"
			entry.stateTextureAtlas = resolvedValue
			entry.stateTextureFileID = nil
		elseif resolvedType == "FILEID" then
			entry.stateTextureType = "FILEID"
			entry.stateTextureFileID = resolvedValue
			entry.stateTextureAtlas = nil
		else
			entry.stateTextureType = nil
			entry.stateTextureAtlas = nil
			entry.stateTextureFileID = nil
		end
	end
	if entry.cooldownTextFont ~= nil and type(entry.cooldownTextFont) ~= "string" then entry.cooldownTextFont = nil end
	if entry.cooldownTextSize ~= nil then entry.cooldownTextSize = Helper.ClampInt(entry.cooldownTextSize, 6, 64, 12) end
	if entry.cooldownTextStyle ~= nil then
		entry.cooldownTextStyle = Helper.NormalizeFontStyleChoice(
			entry.cooldownTextStyle,
			Helper.ENTRY_DEFAULTS.cooldownTextStyle or Helper.PANEL_LAYOUT_DEFAULTS.cooldownTextStyle or globalFontStyleKey()
		)
	end
	if entry.cooldownTextColor ~= nil then entry.cooldownTextColor = Helper.NormalizeColor(entry.cooldownTextColor, Helper.PANEL_LAYOUT_DEFAULTS.cooldownTextColor) end
	if entry.cooldownTextX ~= nil then entry.cooldownTextX = Helper.ClampInt(entry.cooldownTextX, -Helper.OFFSET_RANGE, Helper.OFFSET_RANGE, 0) end
	if entry.cooldownTextY ~= nil then entry.cooldownTextY = Helper.ClampInt(entry.cooldownTextY, -Helper.OFFSET_RANGE, Helper.OFFSET_RANGE, 0) end
	if entry.glowColor ~= nil then entry.glowColor = Helper.NormalizeColor(entry.glowColor, Helper.PANEL_LAYOUT_DEFAULTS.readyGlowColor) end
	if entry.pandemicGlowColor ~= nil then entry.pandemicGlowColor = Helper.NormalizeColor(entry.pandemicGlowColor, Helper.PANEL_LAYOUT_DEFAULTS.readyGlowColor) end
	entry.slotIndex = Helper.NormalizeSlotIndex(entry.slotIndex)
	entry.slotColumn = Helper.NormalizeSlotCoordinate(entry.slotColumn)
	entry.slotRow = Helper.NormalizeSlotCoordinate(entry.slotRow)
	entry.fixedGroupId = Helper.NormalizeFixedGroupId(entry.fixedGroupId)
end

function Helper.SyncOrder(order, map)
	if type(order) ~= "table" or type(map) ~= "table" then return end
	local cleaned = {}
	local seen = {}
	for _, id in ipairs(order) do
		if map[id] and not seen[id] then
			seen[id] = true
			cleaned[#cleaned + 1] = id
		end
	end
	for id in pairs(map) do
		if not seen[id] then cleaned[#cleaned + 1] = id end
	end
	for i = 1, #order do
		order[i] = nil
	end
	for i = 1, #cleaned do
		order[i] = cleaned[i]
	end
end

function Helper.CreatePanel(name, defaults)
	defaults = defaults or {}
	local layoutDefaults = defaults.layout or Helper.PANEL_LAYOUT_DEFAULTS
	local layout = Helper.CopyTableShallow(layoutDefaults)
	local globalFontKey = addon.functions and addon.functions.GetGlobalFontConfigKey and addon.functions.GetGlobalFontConfigKey() or "__EQOL_GLOBAL_FONT__"
	local globalStyle = globalFontStyleKey()
	if layout.stackFont == nil or layout.stackFont == "" then layout.stackFont = globalFontKey end
	if layout.chargesFont == nil or layout.chargesFont == "" then layout.chargesFont = globalFontKey end
	if layout.keybindFont == nil or layout.keybindFont == "" then layout.keybindFont = globalFontKey end
	if layout.cooldownTextFont == nil or layout.cooldownTextFont == "" then layout.cooldownTextFont = globalFontKey end
	if layout.staticTextFont == nil or layout.staticTextFont == "" then layout.staticTextFont = globalFontKey end
	if layout.stackFontStyle == nil or layout.stackFontStyle == "" then layout.stackFontStyle = globalStyle end
	if layout.chargesFontStyle == nil or layout.chargesFontStyle == "" then layout.chargesFontStyle = globalStyle end
	if layout.keybindFontStyle == nil or layout.keybindFontStyle == "" then layout.keybindFontStyle = globalStyle end
	if layout.cooldownTextStyle == nil or layout.cooldownTextStyle == "" then layout.cooldownTextStyle = globalStyle end
	if layout.staticTextStyle == nil or layout.staticTextStyle == "" then layout.staticTextStyle = globalStyle end
	-- Growth Point stores its centered option as TOP internally.
	layout.growthPoint = "TOP"
	layout.showChargesCooldown = true
	layout.chargesHideWhenZero = true
	layout.cdmAuraOverlayEnabled = true
	layout.fixedGroups = {}
	return {
			name = (type(name) == "string" and name ~= "" and name) or L["cooldownPanelDefaultName"],
		enabled = true,
		point = "CENTER",
		x = 0,
		y = 0,
		anchor = {
			point = "CENTER",
			relativePoint = "CENTER",
			relativeFrame = "UIParent",
			x = 0,
			y = 0,
		},
		layout = layout,
		entries = {},
		order = {},
		hideUnavailableEntriesInEditor = true,
	}
end

function Helper.CreateEntry(entryType, idValue, defaults)
	defaults = defaults or {}
	local entryDefaults = defaults.entry or {}
	local entry = Helper.CopyTableShallow(entryDefaults)
	for key, value in pairs(Helper.ENTRY_DEFAULTS) do
		if entry[key] == nil then entry[key] = value end
	end
	entry.type = entryType
	if entryType == "SPELL" then
		entry.spellID = tonumber(idValue)
		entry.showCharges = spellHasCharges(entry.spellID)
		entry.showStacks = false
	elseif entryType == "TOTEM" then
		entry.totemSlot = tonumber(idValue)
		entry.alwaysShow = false
		entry.showCharges = false
		entry.showStacks = false
		entry.glowReady = false
		entry.soundReady = false
	elseif entryType == "CDM_AURA" then
		local cdmAuras = CooldownPanels and CooldownPanels.CDMAuras
		if cdmAuras and cdmAuras.CreateEntryData then
			local created = cdmAuras:CreateEntryData(idValue, nil, defaults)
			if type(created) == "table" then
				for key, value in pairs(created) do
					entry[key] = value
				end
				entry.type = "CDM_AURA"
			end
		end
	elseif entryType == "ITEM" then
		entry.itemID = tonumber(idValue)
		if entry.showItemCount == nil then entry.showItemCount = true end
	elseif entryType == "SLOT" then
		entry.slotID = tonumber(idValue)
	elseif entryType == "STANCE" then
		entry.stanceID = type(idValue) == "string" and string.upper(idValue) or nil
		if CooldownPanels and CooldownPanels.NormalizeStanceEntry then CooldownPanels:NormalizeStanceEntry(entry) end
		entry.alwaysShow = false
		entry.showWhenMissing = false
		entry.showCooldown = false
		entry.showCooldownText = false
		entry.showCooldownTextUseGlobal = false
		entry.glowReady = false
		entry.soundReady = false
	elseif entryType == "MACRO" then
		entry.macroID = tonumber(idValue)
	end
	local auraPresets = CooldownPanels and CooldownPanels.AuraPresets
	if auraPresets and auraPresets.NormalizeGroupedSpellEntry and auraPresets:NormalizeGroupedSpellEntry(entry) then
		local cdmAuras = CooldownPanels.CDMAuras
		if entry.type == "CDM_AURA" and cdmAuras and cdmAuras.NormalizeEntry then cdmAuras:NormalizeEntry(entry, defaults) end
	end
	return entry
end

function Helper.GetEntryKey(panelId, entryId) return tostring(panelId) .. ":" .. tostring(entryId) end

function Helper.NormalizeDisplayCount(value)
	if value == nil then return nil end
	if issecretvalue and issecretvalue(value) then return value end
	if value == "" then return nil end
	return value
end

function Helper.HasDisplayCount(value)
	if value == nil then return false end
	if issecretvalue and issecretvalue(value) then return true end
	return value ~= ""
end

Helper.Keybinds = Helper.Keybinds or {}
local Keybinds = Helper.Keybinds

local DEFAULT_ACTION_BUTTON_NAMES = {
	"ActionButton",
	"MultiBarBottomLeftButton",
	"MultiBarBottomRightButton",
	"MultiBarLeftButton",
	"MultiBarRightButton",
	"MultiBar5Button",
	"MultiBar6Button",
	"MultiBar7Button",
}

local THIRD_PARTY_ACTION_BUTTON_PREFIXES = {
	{ prefix = "DominosActionButton", count = 180 },
	{ prefix = "BT4Button", count = 180 },
	{ prefix = "MultiBarRightActionButton", count = 12 },
	{ prefix = "MultiBarLeftActionButton", count = 12 },
	{ prefix = "MultiBarBottomRightActionButton", count = 12 },
	{ prefix = "MultiBarBottomLeftActionButton", count = 12 },
	{ prefix = "MultiBar5ActionButton", count = 12 },
	{ prefix = "MultiBar6ActionButton", count = 12 },
	{ prefix = "MultiBar7ActionButton", count = 12 },
}

local ELVUI_ACTION_BARS = 15
local ELVUI_ACTION_BUTTONS = 12

local GetItemInfoInstantFn = C_Item and C_Item.GetItemInfoInstant
local GetInventoryItemID = GetInventoryItemID
local GetActionDisplayCount = C_ActionBar and C_ActionBar.GetActionDisplayCount
local GetMacroIndexByName = GetMacroIndexByName
local GetMacroInfo = GetMacroInfo
local FindSpellActionButtons = C_ActionBar and C_ActionBar.FindSpellActionButtons
local issecretvalue = _G.issecretvalue
local RangeIndicatorText = RANGE_INDICATOR
local DotIndicatorText = "\226\151\143"
local strtrimFn = strtrim

local function getEffectiveSpellId(spellId)
	return Helper.GetEffectiveSpellId(spellId)
end

local function getBaseSpellId(spellId)
	return Helper.GetBaseSpellId(spellId)
end

local function getRoot()
	if CooldownPanels and CooldownPanels.GetRoot then return CooldownPanels:GetRoot() end
	return nil
end

local function getRuntime(panelId)
	CooldownPanels.runtime = CooldownPanels.runtime or {}
	local runtime = CooldownPanels.runtime[panelId]
	if not runtime then
		runtime = {}
		CooldownPanels.runtime[panelId] = runtime
	end
	return runtime
end

local function getActionSlotForSpell(spellId)
	if not spellId then return nil end
	if ActionButtonUtil and ActionButtonUtil.GetActionButtonBySpellID then
		local button = ActionButtonUtil.GetActionButtonBySpellID(spellId, false, false)
		if button and button.action then return button.action end
	end
	if FindSpellActionButtons then
		local slots = FindSpellActionButtons(spellId)
		if type(slots) == "table" and slots[1] then return slots[1] end
	end
	return nil
end

local function getActionDisplayCountForSpell(spellId)
	if not GetActionDisplayCount then return nil end
	local slot = getActionSlotForSpell(spellId)
	if not slot then return nil end
	return GetActionDisplayCount(slot)
end

function Helper.GetActionDisplayCountForSpell(spellId)
	if not spellId then return nil end
	return Helper.NormalizeDisplayCount(getActionDisplayCountForSpell(spellId))
end

local function getButtonActionSlot(button)
	if not button then return nil end
	local slot = tonumber(button.action)
	if not slot and button.GetAttribute then slot = tonumber(button:GetAttribute("action")) end
	if slot and slot > 0 then return slot end
	return nil
end

local function getCachedActionButtons()
	local runtime = CooldownPanels.runtime or {}
	if runtime._eqolActionButtons then return runtime._eqolActionButtons end
	local buttons = {}
	local seen = {}

	for _, info in ipairs(THIRD_PARTY_ACTION_BUTTON_PREFIXES) do
		for i = 1, info.count do
			local button = _G[info.prefix .. i]
			if button and not seen[button] then
				seen[button] = true
				buttons[#buttons + 1] = button
			end
		end
	end

	for bar = 1, ELVUI_ACTION_BARS do
		for buttonIndex = 1, ELVUI_ACTION_BUTTONS do
			local button = _G["ElvUI_Bar" .. bar .. "Button" .. buttonIndex]
			if button and not seen[button] then
				seen[button] = true
				buttons[#buttons + 1] = button
			end
		end
	end

	local buttonNames = (ActionButtonUtil and ActionButtonUtil.ActionBarButtonNames) or DEFAULT_ACTION_BUTTON_NAMES
	local buttonCount = NUM_ACTIONBAR_BUTTONS or 12
	for _, prefix in ipairs(buttonNames) do
		for i = 1, buttonCount do
			local button = _G[prefix .. i]
			if button and not seen[button] then
				seen[button] = true
				buttons[#buttons + 1] = button
			end
		end
	end

	runtime._eqolActionButtons = buttons
	CooldownPanels.runtime = runtime
	return buttons
end

local function eachActionButton(callback)
	if type(callback) ~= "function" then return end
	local buttons = getCachedActionButtons()
	for i = 1, #buttons do
		callback(buttons[i])
	end
end

local function normalizeBindingText(text)
	if type(text) ~= "string" then return nil end
	if strtrimFn then text = strtrimFn(text) end
	if text == "" or text == DotIndicatorText or text == RangeIndicatorText then return nil end
	return text
end

local function getDisplayedHotKeyText(button)
	if not button then return nil end
	local hotKey = button.HotKey
	if not (hotKey and hotKey.GetText) then return nil end
	return normalizeBindingText(hotKey:GetText())
end

function Helper.UpdateActionDisplayCountsForSpell(spellId, baseSpellId)
	if not GetActionDisplayCount then return false end
	local id = tonumber(spellId)
	local baseId = tonumber(baseSpellId)
	local runtime = CooldownPanels.runtime
	local index = runtime and runtime.spellIndex
	if not index then return false end

	local panels = {}
	if id and index[id] then
		for panelId in pairs(index[id]) do
			panels[panelId] = true
		end
	end
	if baseId and index[baseId] then
		for panelId in pairs(index[baseId]) do
			panels[panelId] = true
		end
	end
	if not next(panels) then return false end

	runtime.actionDisplayCounts = runtime.actionDisplayCounts or {}
	local cache = runtime.actionDisplayCounts

	for panelId in pairs(panels) do
		local panel = CooldownPanels:GetPanel(panelId)
		if panel and panel.entries then
			local runtimePanel = getRuntime(panelId)
			local entryToIcon = runtimePanel.entryToIcon
			local needsRefresh = false
			for entryId, entry in pairs(panel.entries) do
				if entry and entry.type == "SPELL" and entry.showStacks == true and entry.spellID then
					local entrySpellId = entry.spellID
					local effectiveId = getEffectiveSpellId(entrySpellId)
					local matches = (id and (entrySpellId == id or effectiveId == id)) or (baseId and (entrySpellId == baseId or effectiveId == baseId))
					if matches then
						local displayCount = Helper.GetActionDisplayCountForSpell(effectiveId) or (effectiveId ~= entrySpellId and Helper.GetActionDisplayCountForSpell(entrySpellId) or nil)
						cache[Helper.GetEntryKey(panelId, entryId)] = displayCount

						local icon = entryToIcon and entryToIcon[entryId]
						if icon then
							if displayCount ~= nil then
								icon.count:SetText(displayCount)
								icon.count:Show()
							else
								icon.count:Hide()
								needsRefresh = true
							end
						else
							if displayCount ~= nil then needsRefresh = true end
						end
					end
				end
			end
			if needsRefresh then
				if CooldownPanels:GetPanel(panelId) then CooldownPanels:RefreshPanel(panelId) end
			end
		end
	end
	return true
end

local function getActionButtonSlotMap()
	local runtime = CooldownPanels.runtime or {}
	if runtime._eqolActionButtonSlotMap then return runtime._eqolActionButtonSlotMap end
	local map = {}
	eachActionButton(function(button)
		local slot = getButtonActionSlot(button)
		if slot and map[slot] == nil then map[slot] = button end
	end)
	runtime._eqolActionButtonSlotMap = map
	CooldownPanels.runtime = runtime
	return map
end

local function getBindingTextForButton(button)
	if not button then return nil end
	local key = nil
	if GetBindingKey then
		if button.bindingAction then key = GetBindingKey(button.bindingAction) end
		if not key and button.commandName then key = GetBindingKey(button.commandName) end
		if not key and type(button.config) == "table" and button.config.keyBoundTarget then key = GetBindingKey(button.config.keyBoundTarget) end
		if not key and button.GetName then
			local name = button:GetName()
			if name and name ~= "" then key = GetBindingKey("CLICK " .. name .. ":LeftButton") end
		end
	end
	local text = key and GetBindingText and GetBindingText(key, 1)
	text = normalizeBindingText(text)
	if not text then text = getDisplayedHotKeyText(button) end
	return text
end

local function formatKeybindText(text)
	if type(text) ~= "string" or text == "" then return text end
	local labels = addon and addon.ActionBarLabels
	if labels and labels.ShortenHotkeyText then return labels.ShortenHotkeyText(text) end
	return text
end

local function getBindingTextForActionSlot(slot)
	if not slot then return nil end
	local map = getActionButtonSlotMap()
	local text = map and getBindingTextForButton(map[slot])
	if text then return text end
	return nil
end

function Keybinds.GetActionSlotState(slot, button, keyText, actionType, actionId)
	slot = tonumber(slot)
	if not slot or slot <= 0 then return nil, false end
	button = button or getActionButtonSlotMap()[slot]
	if not button then return nil, false end
	keyText = keyText or getBindingTextForButton(button)
	if not keyText then return nil, false end
	if actionType == nil and Api.GetActionInfo then actionType, actionId = Api.GetActionInfo(slot) end
	if actionType ~= "spell" and actionType ~= "item" and actionType ~= "macro" then return nil, false end
	actionId = tonumber(actionId)
	if not actionId then return nil, false end

	local runtime = CooldownPanels.runtime or {}
	local tracked = runtime.keybindTrackedActions
	local relevant = false
	local resolvedSignature = ""
	if tracked then
		local function isTrackedSpell(spellId)
			return spellId ~= nil and tracked.spell[spellId] == true
		end
		if actionType == "spell" then
			local effectiveId = getEffectiveSpellId(actionId)
			local baseId = getBaseSpellId(actionId)
			relevant = isTrackedSpell(actionId) or isTrackedSpell(effectiveId) or isTrackedSpell(baseId)
		elseif actionType == "item" then
			relevant = tracked.item[actionId] == true
		else
			local macroName = Api.GetActionText and Api.GetActionText(slot) or nil
			if not macroName and Api.GetMacroInfo then macroName = Api.GetMacroInfo(actionId) end
			if CooldownPanels.NormalizeMacroName then macroName = CooldownPanels.NormalizeMacroName(macroName) end
			relevant = tracked.macro[actionId] == true or (macroName and tracked.macroName[macroName] == true) or false
			local resolved = CooldownPanels.ResolveMacroEntry and CooldownPanels.ResolveMacroEntry({
				type = "MACRO",
				macroID = actionId,
				macroName = macroName,
			})
			if resolved and resolved.kind == "SPELL" then
				local spellId = tonumber(resolved.spellID)
				local effectiveId = getEffectiveSpellId(spellId)
				local baseId = getBaseSpellId(spellId)
				relevant = relevant or isTrackedSpell(spellId) or isTrackedSpell(effectiveId) or isTrackedSpell(baseId)
				resolvedSignature = ":S" .. tostring(spellId or "")
			elseif resolved and resolved.kind == "ITEM" then
				local itemId = tonumber(resolved.itemID)
				relevant = relevant or (itemId ~= nil and tracked.item[itemId] == true)
				resolvedSignature = ":I" .. tostring(itemId or "")
			end
		end
	end

	return actionType .. ":" .. tostring(actionId) .. resolvedSignature .. ":" .. keyText, relevant == true
end

local function getBindingTextForSpell(spellId)
	if not spellId then return nil end
	local text = nil
	if ActionButtonUtil and ActionButtonUtil.GetActionButtonBySpellID then
		text = getBindingTextForButton(ActionButtonUtil.GetActionButtonBySpellID(spellId, false, false))
		if text then return text end
	end
	if FindSpellActionButtons then
		local slots = FindSpellActionButtons(spellId)
		if type(slots) == "table" then
			local seen = {}
			for _, slot in ipairs(slots) do
				if slot and not seen[slot] then
					seen[slot] = true
					text = getBindingTextForActionSlot(slot)
					if text then return text end
				end
			end
			for key, value in pairs(slots) do
				local slot = nil
				if type(value) == "number" then
					slot = value
				elseif value == true and type(key) == "number" then
					slot = key
				end
				if slot and not seen[slot] then
					seen[slot] = true
					text = getBindingTextForActionSlot(slot)
					if text then return text end
				end
			end
		end
	end
	return nil
end

local function addSpellBindingLookup(lookup, spellId, keyText)
	spellId = tonumber(spellId)
	if not (lookup and lookup.spell and spellId and keyText) then return end
	if lookup.spell[spellId] == nil then lookup.spell[spellId] = keyText end
end

local function getLookupSpellBindingText(lookup, spellId)
	local text = lookup and lookup.spell and spellId and lookup.spell[spellId] or nil
	return type(text) == "string" and text or nil
end

local function getLookupSpellBindingTextIfDistinct(lookup, spellId, previousA, previousB, previousC)
	local id = tonumber(spellId)
	if not id then return nil, nil end
	if id == previousA or id == previousB or id == previousC then return nil, id end
	return getLookupSpellBindingText(lookup, id), id
end

local function buildKeybindLookup()
	local runtime = CooldownPanels.runtime or {}
	if runtime._eqolKeybindLookup and runtime._eqolActionSlotKeybindSignatures and runtime._eqolActionSlotKeybindRelevant then return runtime._eqolKeybindLookup end
	local lookup = {
		spell = {},
		item = {},
		macro = {},
		macroName = {},
	}
	local getMacroItem = GetMacroItem
	local getMacroSpell = Api.GetMacroSpell
	local getActionText = Api.GetActionText or GetActionText
	local actionSlotSignatures = {}
	local actionSlotRelevant = {}

	local function addMacroSpellBinding(macroRef, keyText)
		if not (getMacroSpell and macroRef and keyText) then return end
		local macroSpell = getMacroSpell(macroRef)
		local macroSpellId = tonumber(macroSpell)
		if macroSpellId then
			addSpellBindingLookup(lookup, macroSpellId, keyText)
			addSpellBindingLookup(lookup, getEffectiveSpellId(macroSpellId), keyText)
		end
	end

	eachActionButton(function(button)
		local slot = getButtonActionSlot(button)
		if not slot then return end
		local keyText = getBindingTextForButton(button)
		if not (keyText and GetActionInfo) then return end
		local actionType, actionId = GetActionInfo(slot)
		if actionSlotSignatures[slot] == nil then
			local signature, relevant = Keybinds.GetActionSlotState(slot, button, keyText, actionType, actionId)
			actionSlotSignatures[slot] = signature or false
			actionSlotRelevant[slot] = relevant == true
		end
		if actionType == "spell" and actionId then
			local spellId = tonumber(actionId)
			if spellId then
				addSpellBindingLookup(lookup, spellId, keyText)
				addSpellBindingLookup(lookup, getEffectiveSpellId(spellId), keyText)
			end
		elseif actionType == "item" and actionId then
			if not lookup.item[actionId] then lookup.item[actionId] = keyText end
		elseif actionType == "macro" and actionId then
			if not lookup.macro[actionId] then lookup.macro[actionId] = keyText end
			if GetMacroInfo then
				local macroName = GetMacroInfo(actionId)
				if type(macroName) == "string" and macroName ~= "" and not lookup.macroName[macroName] then lookup.macroName[macroName] = keyText end
			end
			addMacroSpellBinding(actionId, keyText)
			if getActionText then
				local macroName = getActionText(slot)
				if type(macroName) == "string" and macroName ~= "" then addMacroSpellBinding(macroName, keyText) end
			end
			if getMacroItem then
				local macroItem = getMacroItem(actionId)
				if macroItem then
					local itemId
					if type(macroItem) == "number" then
						itemId = macroItem
					elseif GetItemInfoInstantFn then
						itemId = GetItemInfoInstantFn(macroItem)
					end
					if itemId and not lookup.item[itemId] then lookup.item[itemId] = keyText end
				end
			end
		end
	end)

	runtime._eqolKeybindLookup = lookup
	runtime._eqolActionSlotKeybindSignatures = actionSlotSignatures
	runtime._eqolActionSlotKeybindRelevant = actionSlotRelevant
	CooldownPanels.runtime = runtime
	return lookup
end

function Keybinds.InvalidateCache()
	if not CooldownPanels.runtime then return end
	CooldownPanels.runtime._eqolActionButtonSlotMap = nil
	CooldownPanels.runtime._eqolKeybindLookup = nil
	CooldownPanels.runtime._eqolKeybindCache = nil
	CooldownPanels.runtime._eqolActionSlotKeybindSignatures = nil
	CooldownPanels.runtime._eqolActionSlotKeybindRelevant = nil
	CooldownPanels.runtime._eqolKeybindLookupGeneration = (CooldownPanels.runtime._eqolKeybindLookupGeneration or 0) + 1
end

function Keybinds.InvalidateButtonList()
	if not CooldownPanels.runtime then return end
	CooldownPanels.runtime._eqolActionButtons = nil
	CooldownPanels.runtime._eqolActionButtonSlotMap = nil
end

function Keybinds.MarkPanelsDirty()
	CooldownPanels.runtime = CooldownPanels.runtime or {}
	CooldownPanels.runtime.keybindPanelsDirty = true
end

function Keybinds.RebuildPanels()
	local root = getRoot()
	if not root or not root.panels then return nil end
	CooldownPanels.runtime = CooldownPanels.runtime or {}
	local runtime = CooldownPanels.runtime
	local panels = {}
	local tracked = {
		spell = {},
		item = {},
		macro = {},
		macroName = {},
	}
	local function addSpell(spellId)
		spellId = tonumber(spellId)
		if spellId then tracked.spell[spellId] = true end
	end
	for panelId, panel in pairs(root.panels) do
		local layout = panel and panel.layout
		if panel and panel.enabled ~= false and layout and layout.keybindsEnabled == true then
			panels[panelId] = true
			for _, entry in pairs(panel.entries or {}) do
				if entry.type == "SPELL" and entry.spellID then
					addSpell(entry.spellID)
					if CooldownPanels.ResolveTrackedSpellID then
						local effectiveId, resolvedId, baseId = CooldownPanels:ResolveTrackedSpellID(entry.spellID)
						addSpell(effectiveId)
						addSpell(resolvedId)
						addSpell(baseId)
					end
				elseif entry.type == "ITEM" and entry.itemID then
					local itemId = CooldownPanels.ResolveEntryItemID and CooldownPanels.ResolveEntryItemID(entry, entry.itemID) or entry.itemID
					itemId = tonumber(itemId)
					local baseItemId = tonumber(entry.itemID)
					if baseItemId then tracked.item[baseItemId] = true end
					if itemId then tracked.item[itemId] = true end
				elseif entry.type == "SLOT" and entry.slotID then
					local itemId = GetInventoryItemID and GetInventoryItemID("player", entry.slotID)
					if itemId then tracked.item[itemId] = true end
				elseif entry.type == "MACRO" then
					local macroId = tonumber(entry.macroID)
					if macroId then tracked.macro[macroId] = true end
					local macroName = type(entry.macroName) == "string" and entry.macroName or nil
					if CooldownPanels.NormalizeMacroName then macroName = CooldownPanels.NormalizeMacroName(macroName) end
					if macroName and macroName ~= "" then tracked.macroName[macroName] = true end
				end
			end
		end
	end
	runtime.keybindPanels = panels
	runtime.keybindTrackedActions = tracked
	runtime._eqolActionSlotKeybindSignatures = nil
	runtime._eqolActionSlotKeybindRelevant = nil
	runtime.keybindPanelsDirty = nil
	return panels
end

function Keybinds.ShouldRefreshForActionSlot(slot)
	slot = tonumber(slot)
	if not slot or slot <= 0 then return true end
	local runtime = CooldownPanels.runtime
	if not runtime then return true end
	if not runtime.keybindTrackedActions then Keybinds.RebuildPanels() end

	local signatures = runtime._eqolActionSlotKeybindSignatures
	local relevance = runtime._eqolActionSlotKeybindRelevant
	if not signatures or not relevance then
		buildKeybindLookup()
		signatures = runtime._eqolActionSlotKeybindSignatures or {}
		relevance = runtime._eqolActionSlotKeybindRelevant or {}
	end

	local previousSignature = signatures[slot]
	local previousRelevant = relevance[slot] == true
	local currentSignature, currentRelevant = Keybinds.GetActionSlotState(slot)
	currentSignature = currentSignature or false
	signatures[slot] = currentSignature
	relevance[slot] = currentRelevant == true
	if previousSignature == nil then return currentRelevant == true end
	if previousSignature == currentSignature then return false end
	return previousRelevant or currentRelevant == true
end

function Keybinds.HasPanels()
	local runtime = CooldownPanels.runtime
	if not runtime then return false end
	local panels = (runtime.keybindPanelsDirty or runtime.keybindPanels == nil) and Keybinds.RebuildPanels() or runtime.keybindPanels
	return panels ~= nil and next(panels) ~= nil
end

local function refreshPanelKeybindsOnly(panelId)
	if not panelId then return false end
	if not (CooldownPanels and CooldownPanels.GetPanel) then return false end
	if CooldownPanels.IsInEditMode and CooldownPanels:IsInEditMode() == true then return false end
	if CooldownPanels.IsPanelLayoutEditActive and CooldownPanels:IsPanelLayoutEditActive(panelId) then return false end

	local panel = CooldownPanels:GetPanel(panelId)
	if not (panel and panel.layout and panel.layout.keybindsEnabled == true) then return true end

	local runtimePanel = getRuntime(panelId)
	local frame = runtimePanel and runtimePanel.frame or nil
	local icons = frame and frame.icons or nil
	local visible = runtimePanel and runtimePanel.visibleEntries or nil
	if not (icons and visible) then return true end

	for i = 1, #icons do
		local icon = icons[i]
		local keybind = icon and icon.keybind or nil
		local data = visible[i]
		if keybind then
			local entry = data and data.entry or nil
			local bars = CooldownPanels and CooldownPanels.Bars or nil
			local barDisplayMode = type(bars) == "table" and type(bars.DISPLAY_MODE) == "table" and bars.DISPLAY_MODE.BAR or "BAR"
			local suppressForBarMode = type(entry) == "table" and type(entry.displayMode) == "string" and string.upper(entry.displayMode) == barDisplayMode
			local show = data and data.layout and data.layout.keybindsEnabled == true and entry ~= nil and not suppressForBarMode
			local text
			if show then
				if entry and entry.type == "SPELL" and data.resolvedType == "SPELL" then
					text = Keybinds.GetEntryKeybindText(data.entry, data.layout, data.effectiveSpellId, data.resolvedSpellId, nil, true)
				else
					text = Keybinds.GetEntryKeybindText(data.entry, data.layout)
				end
			end
			if data then
				data.showKeybinds = show == true
				data.keybindText = text
			end
			if text then
				if keybind.GetText and keybind:GetText() ~= text then keybind:SetText(text) end
				if keybind.IsShown and not keybind:IsShown() then keybind:Show() end
			else
				if keybind.IsShown and keybind:IsShown() then keybind:Hide() end
			end
		end
	end

	return true
end

function Keybinds.RefreshPanels()
	local runtime = CooldownPanels.runtime
	if not runtime then return false end
	local panels = (runtime.keybindPanelsDirty or not runtime.keybindPanels) and Keybinds.RebuildPanels() or runtime.keybindPanels
	if not panels or not next(panels) then return false end
	local refreshed = false
	local enabledPanels = runtime.enabledPanels
	for panelId in pairs(panels) do
		if not enabledPanels or enabledPanels[panelId] == true then
			local ok = refreshPanelKeybindsOnly(panelId)
			if not ok and CooldownPanels.GetPanel and CooldownPanels.RefreshPanel and CooldownPanels:GetPanel(panelId) then
				CooldownPanels:RefreshPanel(panelId)
				ok = true
			end
			refreshed = ok or refreshed
		end
	end
	return refreshed
end

function Keybinds.RequestRefresh(cause, invalidateLookup)
	local runtime = CooldownPanels.runtime
	if not runtime then return end
	if not Keybinds.HasPanels() then return end
	if cause then runtime.keybindRefreshCause = cause end
	if invalidateLookup ~= false then runtime.keybindRefreshInvalidateLookup = true end
	if runtime.keybindRefreshPending then return end
	runtime.keybindRefreshPending = true
	C_Timer.After(0.1, function()
		runtime.keybindRefreshPending = nil
		if not Keybinds.HasPanels() then return end
		runtime.keybindRefreshCauseActive = runtime.keybindRefreshCause
		runtime.keybindRefreshCause = nil
		local shouldInvalidateLookup = runtime.keybindRefreshInvalidateLookup == true
		runtime.keybindRefreshInvalidateLookup = nil
		if shouldInvalidateLookup then Keybinds.InvalidateCache() end
		Keybinds.RefreshPanels()
		runtime.keybindRefreshCauseActive = nil
	end)
end

function Keybinds.GetEntryKeybindText(entry, layout, preEffectiveSpellId, preResolvedSpellId, preStoredBaseSpellId, preResolvedSpellIdsReady)
	if not entry then return nil end
	local entryType = entry.type
	if layout and layout.keybindsIgnoreItems == true and (entryType == "ITEM" or entryType == "SLOT") then return nil end
	local runtime = CooldownPanels.runtime or {}
	runtime._eqolKeybindCache = runtime._eqolKeybindCache or {}
	local generation = runtime._eqolKeybindLookupGeneration or 0
	local ignoreItems = layout and layout.keybindsIgnoreItems == true or false
	local slotItemId
	if entryType == "SLOT" and entry.slotID then slotItemId = GetInventoryItemID and GetInventoryItemID("player", entry.slotID) end
	local resolvedEntryItemId
	if entryType == "ITEM" and entry.itemID then
		resolvedEntryItemId = CooldownPanels.ResolveEntryItemID and CooldownPanels.ResolveEntryItemID(entry, entry.itemID) or entry.itemID
	end
	local resolvedEffectiveSpellId, resolvedSpellId, storedBaseSpellId
	if entryType == "SPELL" and entry.spellID then
		if preResolvedSpellIdsReady == true then
			resolvedEffectiveSpellId = preEffectiveSpellId
			resolvedSpellId = preResolvedSpellId
			storedBaseSpellId = preStoredBaseSpellId or getBaseSpellId(entry.spellID)
		elseif CooldownPanels and CooldownPanels.ResolveTrackedSpellID then
			resolvedEffectiveSpellId, resolvedSpellId, storedBaseSpellId = CooldownPanels:ResolveTrackedSpellID(entry.spellID)
		end
	end
	local effectiveSpellId = tonumber(resolvedEffectiveSpellId or (entryType == "SPELL" and getEffectiveSpellId(entry.spellID) or nil))
	resolvedSpellId = tonumber(resolvedSpellId)
	storedBaseSpellId = tonumber(storedBaseSpellId)
	local entrySpellId = tonumber(entry.spellID)
	if
		entry._eqolKeybindCacheGeneration == generation
		and entry._eqolKeybindCacheIgnoreItems == ignoreItems
		and entry._eqolKeybindCacheType == entryType
		and entry._eqolKeybindCacheSpellID == entry.spellID
		and entry._eqolKeybindCacheEffectiveSpellID == effectiveSpellId
		and entry._eqolKeybindCacheResolvedSpellID == resolvedSpellId
		and entry._eqolKeybindCacheBaseSpellID == storedBaseSpellId
		and entry._eqolKeybindCacheItemID == entry.itemID
		and entry._eqolKeybindCacheResolvedItemID == resolvedEntryItemId
		and entry._eqolKeybindCacheSlotID == entry.slotID
		and entry._eqolKeybindCacheSlotItemID == slotItemId
		and entry._eqolKeybindCacheMacroID == entry.macroID
		and entry._eqolKeybindCacheMacroName == entry.macroName
	then
		return entry._eqolKeybindCacheText or nil
	end

	local cacheValue = effectiveSpellId or resolvedSpellId or storedBaseSpellId or entry.spellID or resolvedEntryItemId or entry.itemID or entry.slotID or entry.macroID or entry.macroName or ""
	local cacheKey = tostring(entryType) .. ":" .. tostring(cacheValue) .. ":" .. tostring(slotItemId or "")
	local cached = runtime._eqolKeybindCache[cacheKey]
	if cached ~= nil then
		entry._eqolKeybindCacheGeneration = generation
		entry._eqolKeybindCacheIgnoreItems = ignoreItems
		entry._eqolKeybindCacheType = entryType
		entry._eqolKeybindCacheSpellID = entry.spellID
		entry._eqolKeybindCacheEffectiveSpellID = effectiveSpellId
		entry._eqolKeybindCacheResolvedSpellID = resolvedSpellId
		entry._eqolKeybindCacheBaseSpellID = storedBaseSpellId
		entry._eqolKeybindCacheItemID = entry.itemID
		entry._eqolKeybindCacheResolvedItemID = resolvedEntryItemId
		entry._eqolKeybindCacheSlotID = entry.slotID
		entry._eqolKeybindCacheSlotItemID = slotItemId
		entry._eqolKeybindCacheMacroID = entry.macroID
		entry._eqolKeybindCacheMacroName = entry.macroName
		entry._eqolKeybindCacheText = cached
		return cached or nil
	end

	local text = nil
	if entryType == "SPELL" and entry.spellID then
		local lookup = buildKeybindLookup()
		local usedA, usedB, usedC
		text, usedA = getLookupSpellBindingTextIfDistinct(lookup, effectiveSpellId)
		if not text then text, usedB = getLookupSpellBindingTextIfDistinct(lookup, resolvedSpellId, usedA) end
		if not text then text, usedC = getLookupSpellBindingTextIfDistinct(lookup, storedBaseSpellId, usedA, usedB) end
		if not text then text = getLookupSpellBindingTextIfDistinct(lookup, entrySpellId, usedA, usedB, usedC) end
	elseif entryType == "ITEM" and entry.itemID then
		local lookup = buildKeybindLookup()
		text = lookup.item and lookup.item[resolvedEntryItemId]
		if not text and resolvedEntryItemId ~= entry.itemID then text = lookup.item and lookup.item[entry.itemID] end
	elseif entryType == "SLOT" and slotItemId then
		local lookup = buildKeybindLookup()
		text = lookup.item and lookup.item[slotItemId]
	elseif entryType == "MACRO" then
		local lookup = buildKeybindLookup()
		local macroId = tonumber(entry.macroID)
		local macroName = type(entry.macroName) == "string" and entry.macroName or nil
		if macroId and lookup.macro then text = lookup.macro[macroId] end
		if not text and macroName and lookup.macroName then text = lookup.macroName[macroName] end
		if not text and macroName and GetMacroIndexByName and lookup.macro then
			local resolvedId = GetMacroIndexByName(macroName)
			if type(resolvedId) == "number" and resolvedId > 0 then text = lookup.macro[resolvedId] end
		end
	end

	text = formatKeybindText(text)
	runtime._eqolKeybindCache[cacheKey] = text or false
	entry._eqolKeybindCacheGeneration = generation
	entry._eqolKeybindCacheIgnoreItems = ignoreItems
	entry._eqolKeybindCacheType = entryType
	entry._eqolKeybindCacheSpellID = entry.spellID
	entry._eqolKeybindCacheEffectiveSpellID = effectiveSpellId
	entry._eqolKeybindCacheResolvedSpellID = resolvedSpellId
	entry._eqolKeybindCacheBaseSpellID = storedBaseSpellId
	entry._eqolKeybindCacheItemID = entry.itemID
	entry._eqolKeybindCacheResolvedItemID = resolvedEntryItemId
	entry._eqolKeybindCacheSlotID = entry.slotID
	entry._eqolKeybindCacheSlotItemID = slotItemId
	entry._eqolKeybindCacheMacroID = entry.macroID
	entry._eqolKeybindCacheMacroName = entry.macroName
	entry._eqolKeybindCacheText = text or false
	CooldownPanels.runtime = runtime
	return text
end

function CooldownPanels:RequestFormDependentRefreshes(stanceID)
	local enabledPanels = self.runtime and self.runtime.enabledPanels
	if not enabledPanels then return end
	for panelID in pairs(enabledPanels) do
		local panel = self:GetPanel(panelID, true)
		for _, entry in pairs(panel and panel.entries or {}) do
			if self.EntryAllowsSpec(entry) then
				local stance = stanceID and entry.type == "STANCE" and self:GetStanceDefinition(entry)
				if entry.stanceFilter ~= nil or (stance and stance.id == stanceID) or (not stanceID and entry.type == "MACRO") then
					self:RequestPanelRefresh(panelID)
					break
				end
			end
		end
	end
end

function CooldownPanels:RequestPanelRefresh(panelId)
	if not panelId then return end
	self.runtime = self.runtime or {}
	local rt = self.runtime

	rt._eqolPanelRefreshQueue = rt._eqolPanelRefreshQueue or {}
	rt._eqolPanelRefreshQueue[panelId] = true

	if rt._eqolPanelRefreshPending then return end
	rt._eqolPanelRefreshPending = true

	RunNextFrame(function()
		local runtime = CooldownPanels.runtime
		if not runtime then return end
		runtime._eqolPanelRefreshPending = nil

		local q = runtime._eqolPanelRefreshQueue
		if not q then return end
		runtime._eqolRuntimePanelRefresh = true

		local startedRuntimeQueryBatch = false
		if CooldownPanels.IsRuntimeQueryBatchActive and CooldownPanels.BeginRuntimeQueryBatch and not CooldownPanels:IsRuntimeQueryBatchActive() then
			CooldownPanels:BeginRuntimeQueryBatch()
			startedRuntimeQueryBatch = true
		end

		for id in pairs(q) do
			q[id] = nil
			if CooldownPanels:GetPanel(id) then CooldownPanels:RefreshPanel(id) end
		end
		runtime._eqolRuntimePanelRefresh = nil

		if startedRuntimeQueryBatch and CooldownPanels.EndRuntimeQueryBatch then CooldownPanels:EndRuntimeQueryBatch() end
	end)
end

function CooldownPanels:RequestEntryRefresh(panelId, entryId)
	if not (panelId and entryId) then return end
	self.runtime = self.runtime or {}
	local rt = self.runtime

	rt._eqolEntryRefreshQueue = rt._eqolEntryRefreshQueue or {}
	local panelQueue = rt._eqolEntryRefreshQueue[panelId]
	if not panelQueue then
		panelQueue = {}
		rt._eqolEntryRefreshQueue[panelId] = panelQueue
	end
	panelQueue[entryId] = true

	if rt._eqolEntryRefreshPending then return end
	rt._eqolEntryRefreshPending = true

	RunNextFrame(function()
		local runtime = CooldownPanels.runtime
		if not runtime then return end
		runtime._eqolEntryRefreshPending = nil

		local q = runtime._eqolEntryRefreshQueue
		if not q then return end
		runtime._eqolEntryRefreshQueue = nil

		for queuedPanelId, entries in pairs(q) do
			local needsPanelRefresh = false
			for queuedEntryId in pairs(entries) do
				if not (CooldownPanels.RefreshRuntimeEntry and CooldownPanels:RefreshRuntimeEntry(queuedPanelId, queuedEntryId)) then
					needsPanelRefresh = true
				end
			end
			if needsPanelRefresh then CooldownPanels:RequestPanelRefresh(queuedPanelId) end
		end
	end)
end

-- Configuration-only diagnostics: never inspect the secret visible aura count.
function Helper.GetCenterWarningEntries(panelId)
	local panel = CooldownPanels:GetPanel(panelId)
	local layout = panel and panel.layout
	local blockers, hasAura = {}, false
	if not CooldownPanels.AuraContainers or not layout then return blockers end
	if Helper.NormalizeLayoutMode(layout.layoutMode, Helper.PANEL_LAYOUT_DEFAULTS.layoutMode) ~= "GRID"
		or Helper.NormalizeGrowthPoint(layout.growthPoint, Helper.PANEL_LAYOUT_DEFAULTS.growthPoint) ~= "TOP" then return blockers end
	for _, entryId in ipairs(panel.order or {}) do
		local entry = panel.entries and panel.entries[entryId]
		if entry and (not CooldownPanels.EntryAllowsRuntimeFilters or CooldownPanels.EntryAllowsRuntimeFilters(entry)) then
			if entry.type == "CDM_AURA" then hasAura = true end
			-- Match the mixed-entry rejection in AuraContainers:ResolveGridGroupPlan.
			if entry.type ~= "CDM_AURA" or entry.displayMode == "BAR" then blockers[#blockers + 1] = { id = entryId, entry = entry } end
		end
	end
	return hasAura and blockers or {}
end

function Helper.GetCenterWarningEntryList(blockers)
	local lines = {}
	for _, blocker in ipairs(blockers) do
		local entry = blocker.entry
		local kind = entry.displayMode == "BAR" and L["Bar"] or CooldownPanels:GetEntryTypeLabel(entry.type)
		local id = entry.spellID or entry.itemID or entry.slotID or entry.macroID
		lines[#lines + 1] = string.format("- %s (%s%s)", CooldownPanels:GetEntryName(entry), kind, id and ", ID " .. tostring(id) or "")
	end
	return table.concat(lines, "\n")
end

function Helper.ConfirmRemoveCenterWarningEntries(panelId)
	if InCombatLockdown() then return end
	local panel = CooldownPanels:GetPanel(panelId)
	local blockers = Helper.GetCenterWarningEntries(panelId)
	if not panel or #blockers == 0 then return end
	local popupKey = "EQOL_COOLDOWN_PANEL_CENTER_BLOCKERS"
	if not StaticPopupDialogs[popupKey] then
		StaticPopupDialogs[popupKey] = {
			text = L["CooldownPanelCenterWarningConfirm"],
			button1 = _G.YES,
			button2 = _G.CANCEL,
			timeout = 0,
			whileDead = true,
			hideOnEscape = true,
			preferredIndex = 3,
			OnAccept = function(_, data)
				if not data or InCombatLockdown() or CooldownPanels:GetPanel(data.panelId) ~= data.panel then return end
				local current = Helper.GetCenterWarningEntries(data.panelId)
				-- Reject stale confirmations after profile, spec, layout or entry changes.
				if #current ~= #data.blockers then return end
				for i, blocker in ipairs(current) do
					if blocker.id ~= data.blockers[i].id or blocker.entry ~= data.blockers[i].entry then return end
				end
				if Helper.GetCenterWarningEntryList(current) ~= data.list then return end
				for _, blocker in ipairs(current) do CooldownPanels:RemoveEntry(data.panelId, blocker.id) end
				CooldownPanels:RefreshEditor()
				CooldownPanels:RefreshLayoutPanelStandaloneMenu()
			end,
		}
	end
	local list = Helper.GetCenterWarningEntryList(blockers)
	StaticPopup_Show(popupKey, panel.name or "", list, { panelId = panelId, panel = panel, blockers = blockers, list = list })
end

function Helper.GetCenterWarningTooltip(panelId)
	local blockers = Helper.GetCenterWarningEntries(panelId)
	if #blockers == 0 then return nil end
	return string.format(L["CooldownPanelCenterWarningTooltip"], Helper.GetCenterWarningEntryList(blockers))
end
