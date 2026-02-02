declare namespace PopupNotification {
	type NotificationType = 'neutral' | 'success' | 'error';
	interface NotificationOptions {
		noSound?: boolean;
	}

	function show(player: Player, message: string, type?: NotificationType, options?: NotificationOptions): void;
}

export = PopupNotification;