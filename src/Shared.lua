--!strict
export type NotificationType = 'neutral' | 'success' | 'error';
export type NotificationOptions = {
	noSound: boolean?,
};

local Shared = {};

Shared.REMOTE_NAME = 'ServerToClient';

return Shared;