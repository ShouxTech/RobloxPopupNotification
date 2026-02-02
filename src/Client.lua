--!strict
local HttpService = game:GetService('HttpService');
local Players = game:GetService('Players');
local TextService = game:GetService('TextService');

local isTypeScriptEnv = script.Parent.Name == 'src';
local dependencies = if isTypeScriptEnv then script.Parent.Parent.Parent else script.Parent.Parent;
local Shared = require(script.Parent.Shared);
local Vide = require(isTypeScriptEnv and dependencies.vide.src or dependencies.Vide);

local localPlayer = Players.LocalPlayer;

local messages = Vide.source({});
local UIScaleSource = Vide.source();
local mainFrameSource = Vide.source();

local MESSAGE_DURATION = 3;
local Y_PADDING = 5;
local MESSAGE_PREFIXES = {
	neutral = '';
	error = '❌ ';
	success = '✅ ';
};
local MESSAGE_SOUNDS = {
	neutral = 'rbxassetid://92137847905691';
	error = 'rbxassetid://120514250651035';
	success = 'rbxassetid://72846155372182';
};

local function Message(props)
	local targetSize = Vide.source(UDim2.new(1, 0, 0, 0));
	local animatedSize = Vide.spring(targetSize, 0.25, 1);
	local messageLabelSource = Vide.source();

	Vide.effect(function()
		local messageLabel = messageLabelSource();
		if not messageLabel then return; end;

		local UIScale = UIScaleSource();
		if not UIScale then return; end;

		local mainFrame = mainFrameSource();
		if not mainFrame then return; end;

		task.spawn(function()
			local textBoundParams = Instance.new('GetTextBoundsParams');
			textBoundParams.Text = messageLabel.Text;
			textBoundParams.Font = messageLabel.FontFace;
			textBoundParams.Size = messageLabel.TextSize;
			-- Use mainFrame.AbsoluteSize instead of messageLabel.AbsoluteSize due to (0, 0) AbsoluteSize on messageLabel at initial check.
			textBoundParams.Width = mainFrame.AbsoluteSize.X / UIScale.Scale; 

			local textSize = TextService:GetTextBoundsAsync(textBoundParams);
			targetSize(UDim2.new(1, 0, 0, textSize.Y + Y_PADDING));

			task.delay(MESSAGE_DURATION - 0.25, function()
				targetSize(UDim2.fromScale(1, 0));
			end);
		end);
	end);

	return Vide.create 'TextLabel' {
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
		Name = 'Message',
		Position = UDim2.fromOffset(35, 45),
		Size = animatedSize,
		Text = function()
			return `{MESSAGE_PREFIXES[props.type]}{props.message}`;
		end;
		TextColor3 = Color3.new(1, 1, 1),
		TextSize = 28,
		TextWrapped = true,
		Vide.action(messageLabelSource),

		Vide.create 'UIStroke' {
			Thickness = 1.5;
		},
	};
end;

local function Gui()
	return Vide.create 'ScreenGui' {
		DisplayOrder = 100,
		Name = 'Messages',
		ResetOnSpawn = false,

		Vide.create 'UIScale' {
			Vide.action(UIScaleSource),
		},

		Vide.create 'Frame' {
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundTransparency = 1,
			Name = 'Main',
			Position = UDim2.fromScale(0.5, 0.75),
			Size = UDim2.fromOffset(700, 40),
			Vide.action(mainFrameSource),

			Vide.create 'UIListLayout' {
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Bottom,
			},

			Vide.indexes(messages, function(item)
				return Message(item());
			end),
		},
	};
end;

local function playMessageSound(messageType)
	local sound = Instance.new('Sound');
	sound.SoundId = MESSAGE_SOUNDS[messageType];
	sound.Parent = localPlayer;
	sound.Ended:Once(function()
		sound:Destroy();
	end);
	sound:Play();
end;

Vide.mount(Gui, localPlayer.PlayerGui);

local PopupNotification = {};

function PopupNotification.show(message: string, notificationType: Shared.NotificationType?, options: Shared.NotificationOptions?)
	notificationType = notificationType or 'neutral';
	options = options or {};

	local key = HttpService:GenerateGUID();

	local newMessages = table.clone(messages());
	newMessages[key] = {
		message = message;
		type = notificationType;
		options = options;
	};
	messages(newMessages);

	if not options.noSound then
		playMessageSound(notificationType);
	end;

	task.delay(MESSAGE_DURATION, function()
		local currentMessages = table.clone(messages());
		currentMessages[key] = nil;
		messages(currentMessages);
	end);
end;

task.spawn(function()
	local remote = script.Parent.Parent:WaitForChild(Shared.REMOTE_NAME, math.huge);
	if not remote then return; end;
	remote.OnClientEvent:Connect(PopupNotification.show);
end);

return PopupNotification;