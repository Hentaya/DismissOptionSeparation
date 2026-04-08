local SPACER_OFFSET_Y = -50
local installed = false

local function ApplyDismissSpacer(_, frame, elementData)
	if not frame or not elementData then
		return
	end

	if elementData.buttonType ~= GOSSIP_BUTTON_TYPE_OPTION then
		return
	end

	local info = elementData.info
	local optionName = info and info.name

	if type(optionName) ~= "string" or not optionName:find(PET_DISMISS, 1, true) then
		return
	end

	local point, relativeTo, relativePoint, xOffset, yOffset = frame:GetPoint(1)
	if not point or not relativeTo then
		return
	end

	-- Store the layout-assigned anchor once for this layout target so we do not
	-- keep subtracting 50 every time the callback runs on the same frame.
	if frame.__dismissSpacerRelativeTo ~= relativeTo then
		frame.__dismissSpacerPoint = point
		frame.__dismissSpacerRelativeTo = relativeTo
		frame.__dismissSpacerRelativePoint = relativePoint
		frame.__dismissSpacerXOffset = xOffset or 0
		frame.__dismissSpacerYOffset = yOffset or 0
	end

	frame:ClearAllPoints()
	frame:SetPoint(
		frame.__dismissSpacerPoint,
		frame.__dismissSpacerRelativeTo,
		frame.__dismissSpacerRelativePoint,
		frame.__dismissSpacerXOffset,
		frame.__dismissSpacerYOffset + SPACER_OFFSET_Y
	)
end

local function InstallDismissSpacer()
	if installed then
		return
	end

	if not ScrollUtil or not ScrollUtil.AddInitializedFrameCallback then
		return
	end

	local scrollBox = GossipFrame and GossipFrame.GreetingPanel and GossipFrame.GreetingPanel.ScrollBox
	if not scrollBox then
		return
	end

	ScrollUtil.AddInitializedFrameCallback(scrollBox, ApplyDismissSpacer, nil, true)
	installed = true
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:SetScript("OnEvent", function(self, event, addonName)
	if event == "PLAYER_LOGIN" then
		InstallDismissSpacer()
	elseif event == "ADDON_LOADED" and addonName == "Blizzard_GossipUI" then
		InstallDismissSpacer()
	end

	if installed then
		self:UnregisterEvent("PLAYER_LOGIN")
		self:UnregisterEvent("ADDON_LOADED")
	end
end)