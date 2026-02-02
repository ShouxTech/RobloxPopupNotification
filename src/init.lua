--!strict
local RunService = game:GetService('RunService');

local Shared = require(script.Shared);

local IS_SERVER = RunService:IsServer();

local Server;
local Client;
if IS_SERVER then
	Server = require(script.Server);
else
	Client = require(script.Client);
end;

local PopupNotification = {};

function PopupNotification.show(player: Player, message: string, notificationType: Shared.NotificationType?, options: Shared.NotificationOptions?)
	if IS_SERVER then
		Server.show(player, message, notificationType, options);
		return;
	end;

	Client.show(message, notificationType, options);
end;

return PopupNotification;