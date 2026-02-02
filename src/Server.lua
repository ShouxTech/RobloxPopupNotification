--!strict
local Shared = require(script.Parent.Shared);

local remote = Instance.new('RemoteEvent');
remote.Name = Shared.REMOTE_NAME;
remote.Parent = script.Parent.Parent;

local PopupNotification = {};

function PopupNotification.show(player: Player, message: string, notificationType: Shared.NotificationType?, options: Shared.NotificationOptions?)
	notificationType = notificationType or 'neutral';
	remote:FireClient(player, message, notificationType, options);
end;

return PopupNotification;