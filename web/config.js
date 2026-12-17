// Public values (not secrets). Verify them against Appwrite > Settings.
window.APP_CONFIG = {
  endpoint: 'https://fra.cloud.appwrite.io/v1',
  project: '6b1c9e2f0000481282e3',
  database: '6b1cbe8f0022610ebdab',
  bucket: 'product-images',
  docsBucket: 'documents',
  receiptsBucket: 'receipts',
  // Subscription: fill these when you start charging, then set subscriptionRequired to true
  instapay: '',            // your InstaPay address, e.g. name@instapay
  price: '',               // monthly price in EGP, e.g. '100'
  subscriptionRequired: false
};
