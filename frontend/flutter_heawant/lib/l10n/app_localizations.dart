import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static final Map<String, Map<String, String>> _localizedStrings = {
    'id': {
      // Umum
      'appTitle': 'HeaWant',
      'appDescription': 'Jual Beli Hewan Kurban Terpercaya',
      'loading': 'Memuat...',
      'error': 'Terjadi kesalahan',
      'success': 'Berhasil',
      'cancel': 'Batal',
      'save': 'Simpan',
      'delete': 'Hapus',
      'confirm': 'Konfirmasi',
      'back': 'Kembali',
      'next': 'Lanjut',
      'search': 'Cari...',
      'noData': 'Tidak ada data',
      'tryAgain': 'Coba Lagi',
      'tryAgainLater': 'Silakan coba lagi nanti',
      'yes': 'Ya',
      'no': 'Tidak',
      'close': 'Tutup',
      'edit': 'Edit',
      'update': 'Perbarui',
      'add': 'Tambah',
      'remove': 'Hapus',
      'view': 'Lihat',
      'details': 'Detail',
      'later': 'Nanti',

      // Auth
      'login': 'Masuk',
      'register': 'Daftar',
      'logout': 'Keluar',
      'email': 'Email',
      'password': 'Password',
      'fullName': 'Nama Lengkap',
      'phone': 'Nomor Telepon',
      'address': 'Alamat',
      'confirmPassword': 'Konfirmasi Password',
      'forgotPassword': 'Lupa Password?',
      'dontHaveAccount': 'Belum punya akun?',
      'alreadyHaveAccount': 'Sudah punya akun?',
      'loginSuccess': 'Login berhasil',
      'registerSuccess': 'Registrasi berhasil',
      'invalidCredentials': 'Email atau password salah',
      'loginRequired': 'Login Diperlukan',
      'loginToOrder': 'Login untuk Order',
      'loginForFullAccess': 'Login untuk akses fitur lengkap',
      'loginToViewOrders': 'Untuk melihat order, silakan login terlebih dahulu',
      'loginToChat': 'Untuk chat dengan admin, silakan login terlebih dahulu',

      // Pengaturan
      'settings': 'Pengaturan',
      'display': 'Tampilan',
      'accountPrivacy': 'Akun & Privasi',
      'darkMode': 'Mode Gelap',
      'changeToDarkMode': 'Ubah tampilan aplikasi ke mode gelap',
      'language': 'Bahasa',
      'chooseLanguage': 'Pilih bahasa untuk aplikasi',
      'changePassword': 'Ubah Kata Sandi',
      'changeYourPassword': 'Ganti kata sandi akun Anda',
      'deleteAccount': 'Hapus Akun',
      'deleteAccountPermanently': 'Hapus akun dan semua data permanen',
      'selectLanguage': 'Pilih Bahasa',
      'changeLanguageConfirmation': 'Ubah bahasa ke {language}?',
      'languageChanged': 'Bahasa diubah ke {language}',
      'darkModeEnabled': 'Mode gelap diaktifkan',
      'darkModeDisabled': 'Mode gelap dimatikan',
      'passwordChanged': 'Password berhasil diubah',
      'deleteRequestSent': 'Permintaan penghapusan akun telah dikirim',
      'currentPassword': 'Password Saat Ini',
      'enterCurrentPassword': 'Masukkan password saat ini',
      'newPassword': 'Password Baru',
      'enterNewPassword': 'Masukkan password baru',
      'confirmNewPassword': 'Konfirmasi password baru',
      'deleteAccountQuestion': 'Hapus Akun?',
      'deleteAccountWarning':
          'Tindakan ini tidak dapat dibatalkan. Semua data Anda akan dihapus secara permanen.',
      'deletionReason': 'Alasan penghapusan akun (opsional)',

      // Home
      'home': 'Beranda',
      'categories': 'Kategori',
      'popular': 'Populer',
      'newArrivals': 'Baru Datang',
      'seeAll': 'Lihat Semua',
      'buyNow': 'Beli Sekarang',
      'addToCart': 'Tambah ke Keranjang',
      'viewDetails': 'Lihat Detail',
      'price': 'Harga',
      'stock': 'Stok',
      'available': 'Tersedia',
      'soldOut': 'Habis',
      'welcome': 'Selamat Datang!',
      'loadingAnimals': 'Memuat data hewan...',
      'noAnimalsAvailable': 'Tidak ada hewan tersedia',

      // Hewan
      'animals': 'Hewan',
      'cow': 'Sapi',
      'goat': 'Kambing',
      'sheep': 'Domba',
      'camel': 'Unta',
      'animalDetails': 'Detail Hewan',
      'loadingAnimalDetails': 'Memuat detail hewan...',
      'animalNotFound': 'Hewan tidak ditemukan',
      'age': 'Usia',
      'weight': 'Berat',
      'color': 'Warna',
      'gender': 'Jenis Kelamin',
      'male': 'Jantan',
      'female': 'Betina',
      'healthStatus': 'Status Kesehatan',
      'healthy': 'Sehat',
      'vaccinated': 'Divaksin',
      'certified': 'Bersertifikat',
      'type': 'Jenis',
      'years': 'tahun',
      'bodyShape': 'Bentuk Tubuh',
      'height': 'Tinggi',
      'specifications': 'Spesifikasi',
      'quantity': 'Jumlah',
      'maxStock': 'Maksimum',
      'stockEmpty': 'Stok habis. Produk ini saat ini tidak tersedia.',

      // Riwayat & Pesanan
      'history': 'Riwayat Transaksi',
      'orders': 'Pesanan',
      'myOrders': 'Pesanan Saya',
      'allTransactions': 'Semua Transaksi',
      'today': 'Hari ini',
      'thisWeek': 'Minggu ini',
      'thisMonth': 'Bulan ini',
      'noTransactionHistory': 'Belum ada riwayat transaksi',
      'transactionWillAppear': 'Transaksi yang selesai akan muncul di sini',
      'order': 'Pesanan',
      'total': 'Total',
      'status': 'Status',
      'date': 'Tanggal',
      'subtotal': 'Subtotal',
      'shipping': 'Pengiriman',
      'tax': 'Pajak',
      'grandTotal': 'Total Keseluruhan',
      'loadingOrders': 'Memuat order...',
      'noOrders': 'Belum ada order',
      'createOrderFromAnimalDetail': 'Silakan buat order dari halaman detail hewan',
      'selectAnimal': 'Pilih Hewan',
      'orderCancelledSuccess': 'Order berhasil dibatalkan',
      'orderCancelFailed': 'Gagal membatalkan order',
      'cancelOrder': 'Batalkan Order',
      'cancelOrderConfirmation': 'Apakah Anda yakin ingin membatalkan order ini?',
      'yesCancel': 'Ya, Batalkan',
      'purchaseItems': 'Item Pembelian',
      'totalPayment': 'Total Pembayaran',
      'confirmViaChat': 'Konfirmasi via Chat',
      'chatAdmin': 'Chat Admin',
      'orderSuccess': 'Order Berhasil!',
      'orderCreatedSuccessfully': 'Order Anda berhasil dibuat',
      'orderFailed': 'Gagal membuat order',
      'createOrder': 'Buat Order',
      'transactions': 'transaksi',

      // Chat
      'chat': 'Chat',
      'chatWithAdmin': 'Chat dengan Admin',
      'chatInfo': 'Gunakan chat ini untuk konfirmasi pesanan atau tanya hal lain',
      'messages': 'Pesan',
      'typeMessage': 'Tulis pesan konfirmasi atau tanya admin...',
      'send': 'Kirim',
      'sendMessageFailed': 'Gagal mengirim pesan',
      'online': 'Online',
      'offline': 'Offline',
      'typing': 'Sedang mengetik...',
      'newMessage': 'Pesan baru',
      'noMessages': 'Belum ada pesan',
      'startConversation': 'Mulai percakapan dengan admin',

      // Profile
      'profile': 'Profil',
      'myProfile': 'Profil Saya',
      'editProfile': 'Edit Profil',
      'wishlist': 'Favorit',
      'notifications': 'Notifikasi',
      'help': 'Bantuan',
      'about': 'Tentang',
      'privacyPolicy': 'Kebijakan Privasi',
      'termsConditions': 'Syarat & Ketentuan',
      'version': 'Versi',
      'logoutConfirm': 'Apakah Anda yakin ingin keluar?',
      'logoutConfirmationMessage': 'Apakah Anda yakin ingin keluar dari akun ini?',
      'user': 'Pengguna',
      'noEmail': 'Tidak ada email',
      'administrator': 'Administrator',
      'updateSuccess': 'Profil berhasil diperbarui',
      'updateFailed': 'Gagal memperbarui profil',
      'enterFullName': 'Masukkan nama lengkap',
      'enterEmail': 'Masukkan email',
      'nameTooShort': 'Nama minimal 2 karakter',
      'mainMenu': 'Menu Utama',
      'helpSupport': 'Bantuan & Dukungan',
      'refresh': 'Refresh',
      'opening': 'Membuka',

      // Pusat Bantuan
      'helpCenter': 'Pusat Bantuan',
      'howCanWeHelp': 'Ada yang bisa kami bantu?',
      'searchHelp': 'Cari jawaban untuk pertanyaan Anda atau hubungi kami',
      'contactUs': 'Hubungi Kami',
      'frequentlyAskedQuestions': 'Pertanyaan yang Sering Diajukan',
      'customerService': 'Layanan Pelanggan',
      'operationalHours': 'Jam Operasional',
      'sendMessage': 'Kirim Pesan',
      'callNow': 'Hubungi Sekarang',
      'sendEmail': 'Kirim Email',
      'whatsapp': 'WhatsApp',
      'contact': 'Hubungi',

      // FAQ
      'faq1': 'Bagaimana cara melakukan pembelian?',
      'faq1Answer':
          '1. Pilih hewan kurban yang diinginkan\n2. Klik tombol "Beli Sekarang"\n3. Isi data diri dan alamat pengiriman\n4. Pilih metode pembayaran\n5. Konfirmasi pesanan',
      'faq2': 'Apa metode pembayaran yang tersedia?',
      'faq2Answer':
          'Kami menerima:\n• Transfer Bank (BCA, BRI, Mandiri, BNI)\n• E-Wallet (OVO, Dana, Gopay, ShopeePay)\n• QRIS\n• COD (Cash On Delivery) untuk area tertentu',
      'faq3': 'Berapa lama waktu pengiriman?',
      'faq3Answer':
          'Waktu pengiriman tergantung lokasi:\n• Jabodetabek: 1-2 hari kerja\n• Jawa: 2-3 hari kerja\n• Luar Jawa: 3-5 hari kerja\n• Papua: 5-7 hari kerja',
      'faq4': 'Bagaimana jika hewan kurban rusak saat pengiriman?',
      'faq4Answer':
          'Kami menjamin kualitas hewan kurban. Jika ada kerusakan:\n1. Foto kondisi hewan saat diterima\n2. Hubungi customer service\n3. Kami akan proses penggantian atau refund\n4. Proses maksimal 3x24 jam',
      'faq5': 'Apakah ada garansi untuk hewan kurban?',
      'faq5Answer':
          'Ya, semua hewan kurban dijamin:\n• Sehat dan bebas penyakit\n• Usia sesuai standar kurban\n• Bobot sesuai yang tertera\n• Sertifikat kesehatan terlampir',
      'faq6': 'Bagaimana cara menghubungi customer service?',
      'faq6Answer':
          'Customer service tersedia:\n• WhatsApp: 0812-3456-7890\n• Email: support@heawant.com\n• Live Chat di aplikasi\n• Telepon: (021) 1234-5678\nJam operasional: 08.00 - 20.00 WIB',

      // Syarat & Ketentuan
      'termsAndConditions': 'Syarat & Ketentuan',
      'agreeToTerms':
          'Dengan menggunakan aplikasi ini, Anda menyetujui syarat dan ketentuan berikut',
      'readCarefully':
          'Harap baca dengan seksama sebelum menggunakan layanan kami.',
      'terms1': '1. Penerimaan Syarat',
      'terms1Content':
          'Dengan mengakses dan menggunakan aplikasi HeaWant, Anda setuju untuk terikat dengan syarat dan ketentuan ini. Jika tidak setuju, harap tidak menggunakan aplikasi.',
      'terms2': '2. Pendaftaran Akun',
      'terms2Content':
          'Untuk menggunakan fitur lengkap:\n• Berusia minimal 17 tahun\n• Menyediakan informasi yang akurat\n• Menjaga kerahasiaan akun\n• Bertanggung jawab atas aktivitas akun',
      'terms3': '3. Pembelian dan Pembayaran',
      'terms3Content':
          'Ketentuan pembelian:\n• Harga dapat berubah sewaktu-waktu\n• Pembayaran harus lengkap sebelum pengiriman\n• Metode pembayaran yang tersedia dapat berubah\n• Pajak dan biaya tambahan sesuai ketentuan',
      'terms4': '4. Pengiriman',
      'terms4Content':
          'Kebijakan pengiriman:\n• Waktu pengiriman estimasi\n• Resiko kerusakan selama pengiriman ditanggung kami\n• Penerima harus memeriksa kondisi barang\n• Biaya pengiriman sesuai lokasi',
      'terms5': '5. Pengembalian dan Refund',
      'terms5Content':
          'Kebijakan pengembalian:\n• Pengembalian dalam 24 jam setelah penerimaan\n• Barang harus dalam kondisi original\n• Biaya pengembalian ditanggung pembeli\n• Refund diproses dalam 3-7 hari kerja',
      'terms6': '6. Larangan Penggunaan',
      'terms6Content':
          'Pengguna dilarang:\n• Melanggar hak kekayaan intelektual\n• Menyebarkan konten ilegal\n• Mengganggu sistem aplikasi\n• Melakukan penipuan atau pemalsuan\n• Menggunakan untuk tujuan ilegal',
      'terms7': '7. Pembatasan Tanggung Jawab',
      'terms7Content':
          'HeaWant tidak bertanggung jawab atas:\n• Gangguan teknis di luar kendali\n• Kesalahan informasi dari pihak ketiga\n• Kerugian tidak langsung\n• Force majeure',
      'terms8': '8. Perubahan Syarat',
      'terms8Content':
          'Kami berhak mengubah syarat dan ketentuan. Perubahan akan diberitahukan dan berlaku efektif setelah dipublikasikan.',
      'terms9': '9. Hukum yang Berlaku',
      'terms9Content':
          'Syarat dan ketentuan ini diatur oleh hukum Republik Indonesia. Sengketa akan diselesaikan di pengadilan yang berwenang di Jakarta.',
      'terms10': '10. Kontak',
      'terms10Content':
          'Untuk pertanyaan tentang syarat dan ketentuan:\n• Email: virzarizky151@gmail.com\n• Telepon: (+62) 856-7442-814\n• Jam operasional: Senin-Jumat, 09.00-17.00 WIB',

      // Kebijakan Privasi
      'privacyPolicyTitle': 'Kebijakan Privasi HeaWant',
      'lastUpdated': 'Terakhir diperbarui',
      'privacyPolicyDescription': 'Dokumen ini menjelaskan bagaimana kami mengumpulkan, menggunakan, dan melindungi data Anda.',
      'privacy1': '1. Informasi yang Kami Kumpulkan',
      'privacy1Content':
          'Kami mengumpulkan informasi berikut untuk memberikan layanan terbaik:\n• Data pribadi (nama, email, nomor telepon)\n• Data transaksi (riwayat pembelian, pembayaran)\n• Data perangkat (IP address, jenis perangkat)\n• Data lokasi (untuk pengiriman)',
      'privacy2': '2. Penggunaan Informasi',
      'privacy2Content':
          'Informasi yang kami kumpulkan digunakan untuk:\n• Memproses pesanan dan pembayaran\n• Mengirimkan notifikasi penting\n• Meningkatkan pengalaman pengguna\n• Mencegah penipuan dan penyalahgunaan\n• Menganalisis tren penggunaan',
      'dataProtection': 'Perlindungan Data',
      'dataProtectionContent': 'Kami melindungi data Anda dengan:\n• Enkripsi data selama transfer\n• Penyimpanan server yang aman\n• Akses terbatas untuk karyawan\n• Audit keamanan berkala\n• Sistem backup yang terjamin',
      'informationSharing': 'Berbagi Informasi',
      'informationSharingContent': 'Kami TIDAK menjual data Anda. Informasi mungkin dibagikan dengan:\n• Mitra pengiriman (untuk pengiriman)\n• Penyedia pembayaran (untuk transaksi)\n• Pihak berwenang (jika diwajibkan hukum)\n• Dengan persetujuan Anda',
      'userRights': 'Hak Pengguna',
      'userRightsContent': 'Anda memiliki hak untuk:\n• Mengakses data pribadi Anda\n• Memperbaiki data yang tidak akurat\n• Menghapus data pribadi\n• Menolak pemrosesan data\n• Mendownload data Anda',
      'cookiesTechnology': 'Cookie dan Teknologi Serupa',
      'cookiesTechnologyContent': 'Kami menggunakan cookie untuk:\n• Mengingat preferensi Anda\n• Menganalisis penggunaan aplikasi\n• Menampilkan konten yang relevan\n• Mengoptimalkan performa',
      'policyChanges': 'Perubahan Kebijakan',
      'policyChangesContent': 'Kami dapat memperbarui kebijakan privasi ini. Perubahan akan diberitahukan melalui:\n• Notifikasi di aplikasi\n• Email kepada pengguna\n• Pembaruan di halaman ini',
      'contactUsContent': 'Untuk pertanyaan tentang kebijakan privasi:\n• Email: privacy@heawant.com\n• Telepon: (021) 1234-5678\n• Alamat: Jl. Contoh No. 123, Jakarta',

      // Validasi
      'requiredField': 'Field ini wajib diisi',
      'invalidEmail': 'Email tidak valid',
      'invalidPhone': 'Nomor telepon tidak valid',
      'passwordTooShort': 'Password minimal 6 karakter',
      'passwordMismatch': 'Password tidak cocok',
      'connectionError': 'Koneksi error',
      'serverError': 'Server error',
      'timeoutError': 'Waktu koneksi habis',

      // Notifikasi
      'notification': 'Notifikasi',
      'newOrder': 'Pesanan Baru',
      'orderShipped': 'Pesanan Dikirim',
      'orderDelivered': 'Pesanan Telah Diterima',
      'promotion': 'Promosi',
      'system': 'Sistem',
      'markAllRead': 'Tandai Semua Sudah Dibaca',
      'clearAll': 'Hapus Semua',

      // Filter & Sort
      'filter': 'Filter',
      'sort': 'Urutkan',
      'sortBy': 'Urutkan Berdasarkan',
      'priceLowToHigh': 'Harga: Rendah ke Tinggi',
      'priceHighToLow': 'Harga: Tinggi ke Rendah',
      'newest': 'Terbaru',
      'oldest': 'Terlama',
      'apply': 'Terapkan',
      'reset': 'Reset',

      // Cart & Checkout
      'cart': 'Keranjang',
      'checkout': 'Checkout',
      'shoppingCart': 'Keranjang Belanja',
      'emptyCart': 'Keranjang kosong',
      'addItemsToCart': 'Tambahkan barang ke keranjang',
      'proceedToCheckout': 'Lanjut ke Pembayaran',
      'paymentMethod': 'Metode Pembayaran',
      'deliveryAddress': 'Alamat Pengiriman',
      'orderSummary': 'Ringkasan Pesanan',
      'placeOrder': 'Pesan Sekarang',
      'orderConfirmation': 'Konfirmasi Pesanan',
      'orderPlaced': 'Pesanan Berhasil',
      'thankYouOrder': 'Terima kasih atas pesanan Anda',
      'orderNumber': 'Nomor Pesanan',
      'estimatedDelivery': 'Perkiraan Pengiriman',
    },
    'en': {
      // General
      'appTitle': 'HeaWant',
      'appDescription': 'Trusted Animal Sacrifice Marketplace',
      'loading': 'Loading...',
      'error': 'An error occurred',
      'success': 'Success',
      'cancel': 'Cancel',
      'save': 'Save',
      'delete': 'Delete',
      'confirm': 'Confirm',
      'back': 'Back',
      'next': 'Next',
      'search': 'Search...',
      'noData': 'No data',
      'tryAgain': 'Try Again',
      'tryAgainLater': 'Please try again later',
      'yes': 'Yes',
      'no': 'No',
      'close': 'Close',
      'edit': 'Edit',
      'update': 'Update',
      'add': 'Add',
      'remove': 'Remove',
      'view': 'View',
      'details': 'Details',
      'later': 'Later',

      // Auth
      'login': 'Login',
      'register': 'Register',
      'logout': 'Logout',
      'email': 'Email',
      'password': 'Password',
      'fullName': 'Full Name',
      'phone': 'Phone Number',
      'address': 'Address',
      'confirmPassword': 'Confirm Password',
      'forgotPassword': 'Forgot Password?',
      'dontHaveAccount': "Don't have an account?",
      'alreadyHaveAccount': 'Already have an account?',
      'loginSuccess': 'Login successful',
      'registerSuccess': 'Registration successful',
      'invalidCredentials': 'Invalid email or password',
      'loginRequired': 'Login Required',
      'loginToOrder': 'Login to Order',
      'loginForFullAccess': 'Login for full access',
      'loginToViewOrders': 'To view orders, please login first',
      'loginToChat': 'To chat with admin, please login first',

      // Settings
      'settings': 'Settings',
      'display': 'Display',
      'accountPrivacy': 'Account & Privacy',
      'darkMode': 'Dark Mode',
      'changeToDarkMode': 'Change application to dark mode',
      'language': 'Language',
      'chooseLanguage': 'Choose application language',
      'changePassword': 'Change Password',
      'changeYourPassword': 'Change your account password',
      'deleteAccount': 'Delete Account',
      'deleteAccountPermanently': 'Delete account and all permanent data',
      'selectLanguage': 'Select Language',
      'changeLanguageConfirmation': 'Change language to {language}?',
      'languageChanged': 'Language changed to {language}',
      'darkModeEnabled': 'Dark mode enabled',
      'darkModeDisabled': 'Dark mode disabled',
      'passwordChanged': 'Password changed successfully',
      'deleteRequestSent': 'Account deletion request has been sent',
      'currentPassword': 'Current Password',
      'enterCurrentPassword': 'Enter current password',
      'newPassword': 'New Password',
      'enterNewPassword': 'Enter new password',
      'confirmNewPassword': 'Confirm new password',
      'deleteAccountQuestion': 'Delete Account?',
      'deleteAccountWarning':
          'This action cannot be undone. All your data will be permanently deleted.',
      'deletionReason': 'Reason for account deletion (optional)',

      // Home
      'home': 'Home',
      'categories': 'Categories',
      'popular': 'Popular',
      'newArrivals': 'New Arrivals',
      'seeAll': 'See All',
      'buyNow': 'Buy Now',
      'addToCart': 'Add to Cart',
      'viewDetails': 'View Details',
      'price': 'Price',
      'stock': 'Stock',
      'available': 'Available',
      'soldOut': 'Sold Out',
      'welcome': 'Welcome!',
      'loadingAnimals': 'Loading animals...',
      'noAnimalsAvailable': 'No animals available',

      // Animals
      'animals': 'Animals',
      'cow': 'Cow',
      'goat': 'Goat',
      'sheep': 'Sheep',
      'camel': 'Camel',
      'animalDetails': 'Animal Details',
      'loadingAnimalDetails': 'Loading animal details...',
      'animalNotFound': 'Animal not found',
      'age': 'Age',
      'weight': 'Weight',
      'color': 'Color',
      'gender': 'Gender',
      'male': 'Male',
      'female': 'Female',
      'healthStatus': 'Health Status',
      'healthy': 'Healthy',
      'vaccinated': 'Vaccinated',
      'certified': 'Certified',
      'type': 'Type',
      'years': 'years',
      'bodyShape': 'Body Shape',
      'height': 'Height',
      'specifications': 'Specifications',
      'quantity': 'Quantity',
      'maxStock': 'Maximum',
      'stockEmpty': 'Stock empty. This product is currently unavailable.',

      // History & Orders
      'history': 'Transaction History',
      'orders': 'Orders',
      'myOrders': 'My Orders',
      'allTransactions': 'All Transactions',
      'today': 'Today',
      'thisWeek': 'This Week',
      'thisMonth': 'This Month',
      'noTransactionHistory': 'No transaction history',
      'transactionWillAppear': 'Completed transactions will appear here',
      'order': 'Order',
      'total': 'Total',
      'status': 'Status',
      'date': 'Date',
      'subtotal': 'Subtotal',
      'shipping': 'Shipping',
      'tax': 'Tax',
      'grandTotal': 'Grand Total',
      'loadingOrders': 'Loading orders...',
      'noOrders': 'No orders yet',
      'createOrderFromAnimalDetail': 'Please create an order from the animal detail page',
      'selectAnimal': 'Select Animal',
      'orderCancelledSuccess': 'Order cancelled successfully',
      'orderCancelFailed': 'Failed to cancel order',
      'cancelOrder': 'Cancel Order',
      'cancelOrderConfirmation': 'Are you sure you want to cancel this order?',
      'yesCancel': 'Yes, Cancel',
      'purchaseItems': 'Purchase Items',
      'totalPayment': 'Total Payment',
      'confirmViaChat': 'Confirm via Chat',
      'chatAdmin': 'Chat Admin',
      'orderSuccess': 'Order Success!',
      'orderCreatedSuccessfully': 'Your order was created successfully',
      'orderFailed': 'Failed to create order',
      'createOrder': 'Create Order',
      'transactions': 'transactions',

      // Chat
      'chat': 'Chat',
      'chatWithAdmin': 'Chat with Admin',
      'chatInfo': 'Use this chat to confirm orders or ask other questions',
      'messages': 'Messages',
      'typeMessage': 'Write a confirmation message or ask admin...',
      'send': 'Send',
      'sendMessageFailed': 'Failed to send message',
      'online': 'Online',
      'offline': 'Offline',
      'typing': 'Typing...',
      'newMessage': 'New message',
      'noMessages': 'No messages yet',
      'startConversation': 'Start conversation with admin',

      // Profile
      'profile': 'Profile',
      'myProfile': 'My Profile',
      'editProfile': 'Edit Profile',
      'wishlist': 'Wishlist',
      'notifications': 'Notifications',
      'help': 'Help',
      'about': 'About',
      'termsConditions': 'Terms & Conditions',
      'version': 'Version',
      'logoutConfirm': 'Are you sure you want to logout?',
      'logoutConfirmationMessage': 'Are you sure you want to log out of this account?',
      'user': 'User',
      'noEmail': 'No email',
      'administrator': 'Administrator',
      'updateSuccess': 'Profile updated successfully',
      'updateFailed': 'Failed to update profile',
      'enterFullName': 'Enter full name',
      'enterEmail': 'Enter email',
      'nameTooShort': 'Name must be at least 2 characters',
      'mainMenu': 'Main Menu',
      'helpSupport': 'Help & Support',
      'refresh': 'Refresh',
      'opening': 'Opening',

      // Help Center
      'helpCenter': 'Help Center',
      'howCanWeHelp': 'How can we help?',
      'searchHelp': 'Search for answers or contact us',
      'contactUs': 'Contact Us',
      'frequentlyAskedQuestions': 'Frequently Asked Questions',
      'customerService': 'Customer Service',
      'operationalHours': 'Operational Hours',
      'sendMessage': 'Send Message',
      'callNow': 'Call Now',
      'sendEmail': 'Send Email',
      'whatsapp': 'WhatsApp',
      'contact': 'Contact',

      // FAQ
      'faq1': 'How to make a purchase?',
      'faq1Answer':
          '1. Select the desired sacrificial animal\n2. Click the "Buy Now" button\n3. Fill in personal data and shipping address\n4. Choose payment method\n5. Confirm order',
      'faq2': 'What payment methods are available?',
      'faq2Answer':
          'We accept:\n• Bank Transfer (BCA, BRI, Mandiri, BNI)\n• E-Wallet (OVO, Dana, Gopay, ShopeePay)\n• QRIS\n• COD (Cash On Delivery) for specific areas',
      'faq3': 'How long is the delivery time?',
      'faq3Answer':
          'Delivery time depends on location:\n• Jabodetabek: 1-2 business days\n• Java: 2-3 business days\n• Outside Java: 3-5 business days\n• Papua: 5-7 business days',
      'faq4': 'What if the sacrificial animal is damaged during delivery?',
      'faq4Answer':
          'We guarantee the quality of sacrificial animals. If there is damage:\n1. Take photo of animal condition upon receipt\n2. Contact customer service\n3. We will process replacement or refund\n4. Process maximum 3x24 hours',
      'faq5': 'Is there a warranty for sacrificial animals?',
      'faq5Answer':
          'Yes, all sacrificial animals are guaranteed:\n• Healthy and disease-free\n• Age according to sacrificial standards\n• Weight as stated\n• Health certificate included',
      'faq6': 'How to contact customer service?',
      'faq6Answer':
          'Customer service available:\n• WhatsApp: 0812-3456-7890\n• Email: support@heawant.com\n• Live Chat in the app\n• Phone: (021) 1234-5678\nOperational hours: 08:00 - 20:00 WIB',

      // Terms & Conditions
      'termsAndConditions': 'Terms & Conditions',
      'agreeToTerms': 'By using this app, you agree to the following terms',
      'readCarefully': 'Please read carefully before using our services.',
      'terms1': '1. Acceptance of Terms',
      'terms1Content':
          'By accessing and using the HeaWant application, you agree to be bound by these terms and conditions. If you do not agree, please do not use the application.',
      'terms2': '2. Account Registration',
      'terms2Content':
          'To use full features:\n• Minimum 17 years old\n• Provide accurate information\n• Maintain account confidentiality\n• Responsible for account activities',
      'terms3': '3. Purchase and Payment',
      'terms3Content':
          'Purchase terms:\n• Prices may change at any time\n• Payment must be complete before shipping\n• Available payment methods may change\n• Taxes and additional fees according to regulations',
      'terms4': '4. Shipping',
      'terms4Content':
          'Shipping policy:\n• Estimated delivery time\n• Damage risk during shipping is our responsibility\n• Recipient must check item condition\n• Shipping costs according to location',
      'terms5': '5. Returns and Refunds',
      'terms5Content':
          'Return policy:\n• Return within 24 hours after receipt\n• Items must be in original condition\n• Return costs borne by buyer\n• Refund processed within 3-7 business days',
      'terms6': '6. Prohibited Use',
      'terms6Content':
          'Users are prohibited from:\n• Violating intellectual property rights\n• Distributing illegal content\n• Disrupting the application system\n• Committing fraud or forgery\n• Using for illegal purposes',
      'terms7': '7. Limitation of Liability',
      'terms7Content':
          'HeaWant is not responsible for:\n• Technical disruptions beyond control\n• Incorrect information from third parties\n• Indirect losses\n• Force majeure',
      'terms8': '8. Terms Changes',
      'terms8Content':
          'We reserve the right to change terms and conditions. Changes will be notified and become effective after publication.',
      'terms9': '9. Governing Law',
      'terms9Content':
          'These terms and conditions are governed by the laws of the Republic of Indonesia. Disputes will be resolved in the competent court in Jakarta.',
      'terms10': '10. Contact',
      'terms10Content':
          'For questions about terms and conditions:\n• Email: virzarizky151@gmail.com\n• Phone: (+62) 856-7442-814\n• Operational hours: Monday-Friday, 09:00-17:00 WIB',

      // Privacy Policy
      'privacyPolicy': 'Privacy Policy',
      'privacyPolicyTitle': 'HeaWant Privacy Policy',
      'lastUpdated': 'Last updated',
      'privacyPolicyDescription': 'This document explains how we collect, use, and protect your data.',
      'privacy1': '1. Information We Collect',
      'privacy1Content':
          'We collect the following information to provide the best service:\n• Personal data (name, email, phone number)\n• Transaction data (purchase history, payments)\n• Device data (IP address, device type)\n• Location data (for delivery)',
      'privacy2': '2. Use of Information',
      'privacy2Content':
          'Information we collect is used for:\n• Processing orders and payments\n• Sending important notifications\n• Improving user experience\n• Preventing fraud and abuse\n• Analyzing usage trends',
      'dataProtection': 'Data Protection',
      'dataProtectionContent': 'We protect your data with:\n• Data encryption during transfer\n• Secure server storage\n• Limited employee access\n• Regular security audits\n• Guaranteed backup system',
      'informationSharing': 'Information Sharing',
      'informationSharingContent': 'We do NOT sell your data. Information may be shared with:\n• Delivery partners (for shipping)\n• Payment providers (for transactions)\n• Authorities (if required by law)\n• With your consent',
      'userRights': 'User Rights',
      'userRightsContent': 'You have the right to:\n• Access your personal data\n• Correct inaccurate data\n• Delete personal data\n• Object to data processing\n• Download your data',
      'cookiesTechnology': 'Cookies and Similar Technology',
      'cookiesTechnologyContent': 'We use cookies for:\n• Remembering your preferences\n• Analyzing app usage\n• Displaying relevant content\n• Optimizing performance',
      'policyChanges': 'Policy Changes',
      'policyChangesContent': 'We may update this privacy policy. Changes will be notified through:\n• In-app notifications\n• Email to users\n• Updates on this page',
      'contactUsContent': 'For questions about privacy policy:\n• Email: privacy@heawant.com\n• Phone: (021) 1234-5678\n• Address: Jl. Contoh No. 123, Jakarta',

      // Validation
      'requiredField': 'This field is required',
      'invalidEmail': 'Invalid email',
      'invalidPhone': 'Invalid phone number',
      'passwordTooShort': 'Password must be at least 6 characters',
      'passwordMismatch': 'Passwords do not match',
      'connectionError': 'Connection error',
      'serverError': 'Server error',
      'timeoutError': 'Connection timeout',

      // Notifications
      'notification': 'Notification',
      'newOrder': 'New Order',
      'orderShipped': 'Order Shipped',
      'orderDelivered': 'Order Delivered',
      'promotion': 'Promotion',
      'system': 'System',
      'markAllRead': 'Mark All as Read',
      'clearAll': 'Clear All',

      // Filter & Sort
      'filter': 'Filter',
      'sort': 'Sort',
      'sortBy': 'Sort By',
      'priceLowToHigh': 'Price: Low to High',
      'priceHighToLow': 'Price: High to Low',
      'newest': 'Newest',
      'oldest': 'Oldest',
      'apply': 'Apply',
      'reset': 'Reset',

      // Cart & Checkout
      'cart': 'Cart',
      'checkout': 'Checkout',
      'shoppingCart': 'Shopping Cart',
      'emptyCart': 'Cart is empty',
      'addItemsToCart': 'Add items to cart',
      'proceedToCheckout': 'Proceed to Checkout',
      'paymentMethod': 'Payment Method',
      'deliveryAddress': 'Delivery Address',
      'orderSummary': 'Order Summary',
      'placeOrder': 'Place Order',
      'orderConfirmation': 'Order Confirmation',
      'orderPlaced': 'Order Placed Successfully',
      'thankYouOrder': 'Thank you for your order',
      'orderNumber': 'Order Number',
      'estimatedDelivery': 'Estimated Delivery',
    },
  };

  // Order status maps for each language
  static const Map<String, Map<String, String>> _orderStatus = {
    'id': {
      'pending': 'Menunggu',
      'processing': 'Diproses',
      'shipped': 'Dikirim',
      'delivered': 'Terkirim',
      'cancelled': 'Dibatalkan',
      'rejected': 'Ditolak',
      'accepted': 'Diterima',
    },
    'en': {
      'pending': 'Pending',
      'processing': 'Processing',
      'shipped': 'Shipped',
      'delivered': 'Delivered',
      'cancelled': 'Cancelled',
      'rejected': 'Rejected',
      'accepted': 'Accepted',
    },
  };

  // Helper method untuk translate dengan parameter
  String translate(String key, {Map<String, String>? params}) {
    String? text = _localizedStrings[locale.languageCode]?[key];

    // Jika key tidak ditemukan, cek orderStatus khusus
    if (text == null && key.startsWith('orderStatus.')) {
      final statusKey = key.split('.').last;
      text = _orderStatus[locale.languageCode]?[statusKey];
    }

    // Jika masih null, return key sebagai fallback
    if (text == null) {
      return key;
    }

    // Ganti parameter jika ada
    if (params != null) {
      params.forEach((key, value) {
        text = text!.replaceAll('{$key}', value);
      });
    }

    return text ?? '';
  }

  // Helper methods untuk text yang sering digunakan
  String get settings => translate('settings');
  String get darkMode => translate('darkMode');
  String get language => translate('language');
  String get changePassword => translate('changePassword');
  String get deleteAccount => translate('deleteAccount');
  String get home => translate('home');
  String get profile => translate('profile');
  String get chat => translate('chat');
  String get history => translate('history');
  String get login => translate('login');
  String get logout => translate('logout');
  String get email => translate('email');
  String get password => translate('password');
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['id', 'en'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(AppLocalizations(locale));
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}