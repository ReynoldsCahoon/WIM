--[[
This file contains hooks which are required by WIM's core.
Module specific hooks are found within it's own files.
]]


-------------------------------------------------------------------------------------------
-- The following hooks will account for anything that is being inserted into default chat frame and
-- spoofs other callers into thinking that they are actually linking into the chat frame.
--DEFAULT_CHAT_FRAME.editBox

local Hooked_ChatFrameEditBoxes = {};

local function hookChatFrameEditBox(editBox)
    if(editBox and not Hooked_ChatFrameEditBoxes[editBox:GetName()]) then
        hooksecurefunc(editBox, "Insert", function(self,theText)
				if(WIM.EditBoxInFocus) then
					WIM.EditBoxInFocus:Insert(theText);
				end
			end )


        editBox.wimIsVisible = editBox.IsVisible;
        editBox.IsVisible = function(self)
				if(WIM.EditBoxInFocus) then
					return true;
				else
					return self:wimIsVisible();
				end
			end
        editBox.wimIsShown = editBox.IsShown;
        editBox.IsShown = function(self)
				if(WIM.EditBoxInFocus) then
					return true;
				else
					return self:wimIsShown();
				end
			end

        -- can not hook GetText() because it taints the chat bar. Breaks /tar
        hooksecurefunc(editBox, "SetText", function(self,theText)
				local firstChar = "";
				--if a slash command is being set, ignore it. Let WoW take control of it.
				if(string.len(theText) > 0) then firstChar = string.sub(theText, 1, 1); end
				if(WIM.EditBoxInFocus and firstChar ~= "/") then
					WIM.EditBoxInFocus:SetText(theText);
				end
			end );
        editBox.wimHighlightText = editBox.HighlightText;
        editBox.HighlightText = function(self, theStart, theEnd)
				if(WIM.EditBoxInFocus) then
					WIM.EditBoxInFocus:HighlightText(theStart, theEnd);
				else
					self:wimHighlightText(theStart, theEnd);
				end
			end
        Hooked_ChatFrameEditBoxes[editBox:GetName()] = true;
    end
end

hooksecurefunc("ChatEdit_HandleChatType", function(editBox)
        hookChatFrameEditBox(editBox);
    end);

-- HoT: links only go to an active default chat box, so a focused WIM message box has to take them itself.
-- This must replace the function, not post-hook it: callers act on its return value.
local ChatEdit_InsertLink_orig = ChatEdit_InsertLink;
function ChatEdit_InsertLink(text)
    if(text and WIM.EditBoxInFocus and not ChatEdit_GetActiveWindow()) then
        WIM.EditBoxInFocus:Insert(" "..text);
        return true;
    end
    return ChatEdit_InsertLink_orig(text);
end

-- HoT: the quest log and achievement list only link when a default chat box is active; otherwise they toggle
-- tracking. Their click handlers can't be replaced without tainting the tracker, so link on mouse up instead:
-- a button that is no longer pushed when OnMouseUp returns doesn't fire OnClick.
local function hookLinkButtons(scrollFrame, getLink)
    for _, button in ipairs(scrollFrame and scrollFrame.buttons or {}) do
        button:HookScript("OnMouseUp", function(self)
            if(WIM.EditBoxInFocus and not ChatEdit_GetActiveWindow() and IsModifiedClick("CHATLINK")
                    and self:GetButtonState() == "PUSHED" and self:IsMouseOver()) then
                local link = getLink(self);
                if(link) then
                    ChatEdit_InsertLink(link);
                    self:SetButtonState("NORMAL");
                end
            end
        end);
    end
end

hookLinkButtons(QuestLogScrollFrame, function(button)
    return not button.isHeader and GetQuestLink(button:GetID());
end);

local function hookAchievementButtons()
    hookLinkButtons(AchievementFrameAchievementsContainer, function(button)
        return button.id and GetAchievementLink(button.id);
    end);
end

if(IsAddOnLoaded("Blizzard_AchievementUI")) then
    hookAchievementButtons();
else
    local loader = CreateFrame("Frame");
    loader:RegisterEvent("ADDON_LOADED");
    loader:SetScript("OnEvent", function(self, event, addon)
        if(addon == "Blizzard_AchievementUI") then
            self:UnregisterEvent("ADDON_LOADED");
            hookAchievementButtons();
        end
    end);
end

   
function WIM.getVisibleChatFrameEditBox()
    for eb in pairs(Hooked_ChatFrameEditBoxes) do
        if _G[eb]:wimIsVisible() then
            return _G[eb];
        end
    end
end


-------------------------------------------------------------------------------------------

--ItemRef Definitions
local registeredItemRef = {};
function WIM.RegisterItemRefHandler(cmd, fun)
    registeredItemRef[cmd] = fun;
end
local ItemRefTooltip_SetHyperlink = ItemRefTooltip.SetHyperlink;
ItemRefTooltip.SetHyperlink = function(self, link)
    for cmd, fun in pairs(registeredItemRef) do
        if(string.match(link, "^"..cmd..":")) then
            fun(link);
            return;
        end
    end
    ItemRefTooltip_SetHyperlink(self, link);
end




