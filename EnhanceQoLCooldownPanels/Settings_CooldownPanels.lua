local parentAddonName = "EnhanceQoL"
local addonName, addon = ...

if _G[parentAddonName] then
	addon = _G[parentAddonName]
else
	error(parentAddonName .. " is not loaded")
end

local L = LibStub("AceLocale-3.0"):GetLocale("EnhanceQoL")

local cat = addon.SettingsLayout and addon.SettingsLayout.rootUI
if not (cat and addon.functions and addon.functions.SettingsCreateExpandableSection) then return end

local expandable = addon.functions.SettingsCreateExpandableSection(cat, {
	name = L["Cooldown Panels"] or "Cooldown Panels",
	description = L["configCenterPageDescCooldownPanels"]
		or "Create and manage custom cooldown panels, then edit tracked abilities, layout and visibility in the panel editor.",
	newTagID = "CooldownPanels",
	iconKey = "cooldownpanels",
	modernCategory = "suites",
	expanded = false,
	colorizeTitle = false,
})

local function withCooldownPanels(action)
	local panels = addon.Aura and addon.Aura.CooldownPanels
	if not panels then return end
	action(panels)
end

local function openEditorExclusively(panels)
	if not panels then return end
	local editorFrame
	if panels.OpenPreferredEditor then
		editorFrame = panels:OpenPreferredEditor()
	elseif panels.OpenBlizzardEditor then
		editorFrame = panels:OpenBlizzardEditor()
	elseif panels.OpenEditor then
		editorFrame = panels:OpenEditor()
	end
	if editorFrame and addon.functions.HideConfigCenterUntilFrameHidden then
		addon.functions.HideConfigCenterUntilFrameHidden(editorFrame)
	end
end

addon.functions.SettingsCreateButton(cat, {
	text = L["CooldownPanelOpenEditor"] or "Open Cooldown Panel Editor",
	func = function()
		withCooldownPanels(function(panels)
			openEditorExclusively(panels)
		end)
	end,
	parentSection = expandable,
})

addon.functions.SettingsCreateButton(cat, {
	text = L["Add Panel"] or "Add Panel",
	func = function()
		withCooldownPanels(function(panels)
			local panelId = panels:CreatePanel(L["CooldownPanelNewPanel"] or "New Panel")
			if panelId then panels:SelectPanel(panelId) end
			openEditorExclusively(panels)
		end)
	end,
	parentSection = expandable,
})

addon.functions.SettingsCreateInlineHint(cat, string.format(L["EditorMacroHint"], "/ecd"), {
	parentSection = expandable,
	id = "cooldownpanels.editorMacroHint",
})

local currentActionPanels = addon.Aura and addon.Aura.CooldownPanels
local currentActionHelper = currentActionPanels and currentActionPanels.helper
if currentActionPanels and currentActionHelper and currentActionPanels.GetCurrentActionGlowSettings then
	local defaults = currentActionHelper.PANEL_LAYOUT_DEFAULTS
	local function getGlowSettings() return currentActionPanels:GetCurrentActionGlowSettings() end
	local function setGlowSetting(field, value) currentActionPanels:SetCurrentActionGlowSetting(field, value) end
	local styles, styleOrder = {}, {}
	for _, option in ipairs(currentActionHelper.GLOW_STYLE_OPTIONS or {}) do
		if option.value ~= "TINT_BORDER" then
			styles[option.value] = L[option.labelKey] or option.fallback
			styleOrder[#styleOrder + 1] = option.value
		end
	end
	addon.functions.SettingsCreateSectionHeader(cat, L["CooldownPanelCurrentActionGlowSettings"] or "Queued or active action glow", {
		parentSection = expandable,
		headerStyle = "subtle",
	})
	addon.functions.SettingsCreateDropdown(cat, {
		var = "cooldownPanelCurrentActionGlowStyle",
		text = L["Glow style"] or "Glow style",
		list = styles,
		orderList = styleOrder,
		default = defaults.readyGlowStyle,
		storage = false,
		get = function() return getGlowSettings().style end,
		func = function(value) setGlowSetting("style", value) end,
		parentSection = expandable,
	})
	addon.functions.SettingsCreateColorPicker(cat, {
		var = "cooldownPanelCurrentActionGlowColor",
		text = L["Glow color"] or "Glow color",
		hasOpacity = true,
		getColor = function()
			local color = getGlowSettings().color
			return color[1], color[2], color[3], color[4]
		end,
		setColor = function(_, r, g, b, a) setGlowSetting("color", { r, g, b, a }) end,
		getDefaultColor = function() return unpack(defaults.readyGlowColor) end,
		parentSection = expandable,
	})
	for _, option in ipairs({
		{ field = "inset", label = L["Glow inset"] or "Glow inset", min = -(currentActionHelper.GLOW_INSET_RANGE or 20), max = currentActionHelper.GLOW_INSET_RANGE or 20, step = 1, default = defaults.readyGlowInset },
		{ field = "count", label = L["CooldownPanelPixelGlowLines"] or "Pixel glow lines", min = 1, max = 32, step = 1, default = defaults.glowPixelCount },
		{ field = "frequency", label = L["CooldownPanelPixelGlowSpeed"] or "Pixel glow speed", min = 0.05, max = 2, step = 0.05, default = defaults.glowPixelSpeed },
		{ field = "thickness", label = L["CooldownPanelGlowThickness"] or "Glow thickness", min = 1, max = 10, step = 1, default = defaults.glowPixelThickness },
	}) do
		local setting = option
		addon.functions.SettingsCreateSlider(cat, {
			var = "cooldownPanelCurrentActionGlow_" .. setting.field,
			text = setting.label,
			min = setting.min,
			max = setting.max,
			step = setting.step,
			default = setting.default,
			storage = false,
			get = function() return getGlowSettings()[setting.field] end,
			func = function(value) setGlowSetting(setting.field, value) end,
			parentSection = expandable,
		})
	end
	addon.functions.SettingsCreateCheckbox(cat, {
		var = "cooldownPanelCurrentActionGlowBorder",
		text = L["CooldownPanelPixelGlowBorder"] or "Pixel glow border",
		default = false,
		storage = false,
		get = function() return getGlowSettings().border end,
		func = function(value) setGlowSetting("border", value == true) end,
		parentSection = expandable,
	})
end

local function registerAuraPresetTrackingSettings()
	local panels = addon.Aura and addon.Aura.CooldownPanels
	local presets = panels and panels.AuraPresets
	if
		not (
			presets
			and presets.GetCombinedExclusions
			and presets.GetCombinedExclusionKinds
			and presets.AddCombinedExclusion
			and presets.AddCombinedExclusions
			and presets.RemoveCombinedExclusion
		)
	then
		return
	end

	addon.functions.SettingsCreateHeadline(cat, L["CooldownPanelAuraPresetTracking"] or "Automatic effect tracking", {
		parentSection = expandable,
	})

	local refreshQueued = false
	local function queueRuntimeRefresh()
		if refreshQueued then return end
		refreshQueued = true
		C_Timer.After(0, function()
			refreshQueued = false
			if panels.RefreshAllPanels then panels:RefreshAllPanels(true) end
		end)
	end

	local popupKey = "EQOL_COOLDOWN_PANEL_EXCLUSION_ID_TYPE"
	if not StaticPopupDialogs[popupKey] then
		StaticPopupDialogs[popupKey] = {
			text = "%s",
			button1 = L["CooldownPanelAuraPresetExclusionsChooseAura"] or "Aura Spell ID",
			button2 = L["CooldownPanelAuraPresetExclusionsChooseItem"] or "Trinket Item ID",
			button3 = CANCEL,
			selectCallbackByIndex = true,
			timeout = 0,
			whileDead = true,
			hideOnEscape = true,
			preferredIndex = 3,
			OnShow = function(self) self:SetFrameStrata("TOOLTIP") end,
			OnButton1 = function(_, data)
				if data and data.apply then data.apply("AURA") end
			end,
			OnButton2 = function(_, data)
				if data and data.apply then data.apply("TRINKET_ON_USE") end
			end,
			OnButton3 = function() end,
		}
	end

	local function getTypeLabel(row)
		if row.kind == "TRINKET_ON_USE" then return L["CooldownPanelAuraPresetTypeTrinketOnUse"] or "Trinket On Use" end
		local types = {}
		if row.presetKeys.TRINKET_UPTIME then types[#types + 1] = L["CooldownPanelAuraPresetTypeTrinket"] or "Trinket aura" end
		if row.presetKeys.COMBAT_POTION then types[#types + 1] = L["CooldownPanelAuraPresetTypePotion"] or "Combat potion aura" end
		return table.concat(types, " / ")
	end

	local function loadRowName(rowData, label)
		if not (rowData and label) then return end
		if rowData.kind == "TRINKET_ON_USE" and Item and Item.CreateFromItemID then
			local item = Item:CreateFromItemID(rowData.itemID)
			if item and not item:IsItemEmpty() then
				item:ContinueOnItemLoad(function()
					local loadedName = item:GetItemName()
					if loadedName then
						rowData.name = loadedName
						label:SetText(loadedName)
					end
				end)
			end
		elseif rowData.kind == "AURA" and Spell and Spell.CreateFromSpellID then
			local spell = Spell:CreateFromSpellID(rowData.spellID)
			if spell and not spell:IsSpellEmpty() then
				spell:ContinueOnSpellLoad(function()
					local loadedName = spell:GetSpellName()
					if loadedName then
						rowData.name = loadedName
						label:SetText(loadedName)
					end
				end)
			end
		end
	end

	addon.functions.SettingsCreateCustom(cat, {
		id = "CooldownPanelAuraPresetExclusions",
		var = "CooldownPanelAuraPresetExclusions",
		text = L["CooldownPanelAuraPresetExclusions"] or "Excluded automatic effects",
		desc = L["CooldownPanelAuraPresetExclusionsDesc"],
		newTagID = "CooldownPanelAuraPresetExclusions",
		parentSection = expandable,
		getHeight = function() return 140 + (#presets:GetCombinedExclusions() * 28) end,
		render = function(parent, _, _, state)
			local frame = CreateFrame("Frame", nil, parent)
			frame:SetAllPoints()
			local input = CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
			input:SetPoint("TOPLEFT", 8, -4)
			input:SetPoint("TOPRIGHT", -112, -4)
			input:SetHeight(24)
			input:SetAutoFocus(false)
			input:SetNumeric(true)
			input:SetTextInsets(8, 8, 0, 0)
			input.Instructions = input:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
			input.Instructions:SetPoint("LEFT", 8, 0)
			input.Instructions:SetText(L["CooldownPanelAuraPresetExclusionsPlaceholder"] or "Spell or Item ID")
			input:SetScript("OnTextChanged", function(self) self.Instructions:SetShown(self:GetText() == "") end)

			local addButton = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
			addButton:SetPoint("LEFT", input, "RIGHT", 8, 0)
			addButton:SetSize(88, 24)
			addButton:SetText(_G.ADD or "Add")
			local function finishAdd(changed, matched)
				if matched == 0 then
					input:SetTextColor(1, 0.25, 0.25)
					return false
				end
				input:SetText("")
				input:SetTextColor(1, 1, 1)
				if changed then queueRuntimeRefresh() end
				if state and state.RequestLayout then state:RequestLayout() end
				return true
			end
			local function addValue()
				local id = tonumber(input:GetText())
				local auraMatch, itemMatch = presets:GetCombinedExclusionKinds(id)
				if auraMatch and itemMatch then
					local prompt = string.format(
						L["CooldownPanelAuraPresetExclusionsAmbiguous"] or "ID %d is both a tracked aura Spell ID and a trinket Item ID. Which one do you want to exclude?",
						id
					)
					StaticPopup_Show(popupKey, prompt, nil, {
						apply = function(kind)
							finishAdd(presets:AddCombinedExclusion(id, kind))
						end,
					})
					return
				end
				finishAdd(presets:AddCombinedExclusions(input:GetText()))
			end
			addButton:SetScript("OnClick", addValue)
			input:SetScript("OnEnterPressed", function(self) addValue(); self:ClearFocus() end)
			input:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

			local header = CreateFrame("Frame", nil, frame)
			header:SetPoint("TOPLEFT", 4, -36)
			header:SetPoint("TOPRIGHT", -4, -36)
			header:SetHeight(22)
			header.background = header:CreateTexture(nil, "BACKGROUND")
			header.background:SetAllPoints()
			header.background:SetColorTexture(0.08, 0.08, 0.08, 0.55)
			local function addHeader(text, point, x)
				local label = header:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
				label:SetPoint(point, x, 0)
				label:SetText(text)
				return label
			end
			addHeader(_G.NAME or "Name", "LEFT", 8)
			addHeader("ID", "CENTER", 80)
			addHeader(_G.TYPE or "Type", "RIGHT", -112)

			local rows = presets:GetCombinedExclusions()
			for i = 1, #rows do
				local rowData = rows[i]
				local row = CreateFrame("Frame", nil, frame)
				row:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, -((i - 1) * 28))
				row:SetPoint("TOPRIGHT", header, "BOTTOMRIGHT", 0, -((i - 1) * 28))
				row:SetHeight(28)
				local name = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
				name:SetPoint("LEFT", 8, 0)
				name:SetWidth(260)
				name:SetJustifyH("LEFT")
				name:SetText(rowData.name)
				if rowData.name == tostring(rowData.id) then loadRowName(rowData, name) end
				local id = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
				id:SetPoint("CENTER", 80, 0)
				id:SetText(rowData.id)
				local typeLabel = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
				typeLabel:SetPoint("RIGHT", -112, 0)
				typeLabel:SetText(getTypeLabel(rowData))
				local remove = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
				remove:SetPoint("RIGHT", -4, 0)
				remove:SetSize(88, 22)
				remove:SetText(_G.REMOVE or "Remove")
				remove:SetScript("OnClick", function()
					if presets:RemoveCombinedExclusion(rowData.id, rowData.kind) then queueRuntimeRefresh() end
					if state and state.RequestLayout then state:RequestLayout() end
				end)
			end
			return frame
		end,
		trackCustomized = false,
	})
end

registerAuraPresetTrackingSettings()
