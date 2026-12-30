<<<<<<< HEAD
# Payment Flutter Client

A simple Android Flutter client for the local Node.js payment test API.

## Configure

1. Run your Node.js API on the laptop, listening on `0.0.0.0:3000`.
2. Connect the phone and laptop to the same Wi-Fi.
3. Find the laptop IPv4 address using `ipconfig`.
4. In the app, set the API URL to:
   `http://YOUR_LAPTOP_IP:3000/api/payments`
5. Keep the API key consistent with the Node.js server (`my-secret-key` by default).

The app has a server health-check button and a test-payment button.

## Build APK with GitHub

1. Create a GitHub repository and upload/push this project.
2. Open the repository's **Actions** tab.
3. Run **Build Android APK** (or push to the `main` branch).
4. Open the completed workflow run.
5. Download `payment-client-apk` from **Artifacts**. It contains `app-release.apk`.

This is a test client only. It does not process real bank payments.
=======
# purchase-gate-frontend
purchase-gate-frontend with flutter
>>>>>>> a2179c5e2054a33576770fd6dcb46ec7af0a9e9a
