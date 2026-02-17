import consumer from "./consumer"

// Listen for new messages for any conversation the user is a member of
consumer.subscriptions.create("MessagesChannel", {
    received(data) {
        if (data && data.notification) {
            showMessageNotification(data.notification)
        }
    }
});

function showMessageNotification(message) {

    const notification = document.createElement('div');
    notification.className = 'message-popup-notification';
    notification.innerHTML = `
    <span>${message}</span>
    <button class="close-notification" onclick="this.parentElement.remove()">×</button>
  `;

    notification.style.position = 'fixed';
    notification.style.top = '24px';
    notification.style.right = '32px';
    notification.style.background = '#b11226';
    notification.style.color = '#fff';
    notification.style.padding = '1rem 2rem 1rem 1.2rem';
    notification.style.borderRadius = '10px';
    notification.style.boxShadow = '0 2px 12px rgba(0,0,0,0.18)';
    notification.style.fontSize = '1.1rem';
    notification.style.zIndex = 9999;
    notification.style.display = 'flex';
    notification.style.alignItems = 'center';
    notification.style.gap = '1.2rem';

    document.body.appendChild(notification);

    setTimeout(() => notification.remove(), 7000);
}
