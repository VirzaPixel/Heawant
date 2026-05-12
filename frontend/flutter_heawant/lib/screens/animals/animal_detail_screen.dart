import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/models/animal_model.dart';
import '../../providers/auth_provider.dart';
import '../../core/constants/app_constants.dart';
import '../home/home_screen.dart';

class AnimalDetailScreen extends StatefulWidget {
  final int animalId;

  const AnimalDetailScreen({Key? key, required this.animalId}) : super(key: key);

  @override
  _AnimalDetailScreenState createState() => _AnimalDetailScreenState();
}

class _AnimalDetailScreenState extends State<AnimalDetailScreen> {
  final _supabase = Supabase.instance.client;
  AnimalModel? _animal;
  bool _isLoading = true;
  String? _error;
  int _quantity = 1;
  bool _isOrdering = false;

  @override
  void initState() {
    super.initState();
    _loadAnimal();
  }

  Future<void> _loadAnimal() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await _supabase
          .from('animals')
          .select()
          .eq('id', widget.animalId)
          .single();
          
      _animal = AnimalModel.fromJson(response);
      _error = null;
    } catch (e) {
      print('❌ Error loading animal: $e');
      _error = 'Gagal memuat detail hewan';
      _animal = null;
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _processOrder() async {
    if (_isOrdering || _animal == null) return;
    
    final user = _supabase.auth.currentUser;
    if (user == null) {
       Navigator.pushNamed(context, '/login');
       return;
    }

    setState(() {
      _isOrdering = true;
    });
    
    try {
      // Hitung total amount
      final totalAmount = _animal!.price * _quantity;

      // 1. Create Order dengan total_amount
      final orderResponse = await _supabase
          .from('orders')
          .insert({
            'user_id': user.id,
            'status': 'pending',
            'total_amount': totalAmount,
          })
          .select()
          .single();
      
      final orderId = orderResponse['id'];

      // 2. Create Order Items
      await _supabase
          .from('order_items')
          .insert({
            'order_id': orderId,
            'animal_id': _animal!.id,
            'quantity': _quantity,
          });

      // 3. Update Animal Stock (Optional, usually handled by backend/trigger)
      
      _showOrderSuccess();
      await Future.delayed(Duration(milliseconds: 1500));
      
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => HomeScreen()),
        (route) => false,
      );
      
    } catch (e) {
      print('❌ Error creating order: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal membuat order: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isOrdering = false;
        });
      }
    }
  }

  Widget _buildAnimalImage() {
    final theme = Theme.of(context);
    
    if (_animal == null) {
      return Container(
        height: 300,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              theme.colorScheme.primary.withOpacity(0.1),
              theme.colorScheme.primary.withOpacity(0.05),
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.pets,
                size: 80,
                color: theme.colorScheme.primary.withOpacity(0.3),
              ),
              SizedBox(height: 16),
              Text(
                'Gambar tidak tersedia',
                style: TextStyle(
                  color: theme.colorScheme.onSurface.withOpacity(0.5),
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final imageUrl = _animal!.imageUrl;
    
    if (imageUrl == null || imageUrl.isEmpty) {
      return Container(
        height: 300,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              theme.colorScheme.primary.withOpacity(0.1),
              theme.colorScheme.primary.withOpacity(0.05),
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.pets,
                size: 80,
                color: theme.colorScheme.primary.withOpacity(0.3),
              ),
              SizedBox(height: 16),
              Text(
                'Gambar tidak tersedia',
                style: TextStyle(
                  color: theme.colorScheme.onSurface.withOpacity(0.5),
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      );
    }

    String finalUrl = imageUrl;
    if (!finalUrl.startsWith('http')) {
      if (!finalUrl.startsWith('/')) {
        finalUrl = '/$finalUrl';
      }
      finalUrl = '${AppConstants.baseUrl}$finalUrl';
    }

    return Container(
      height: 300,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            theme.colorScheme.primary.withOpacity(0.3),
            theme.colorScheme.primary.withOpacity(0.1),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.network(
              finalUrl,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Center(
                  child: CircularProgressIndicator(
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded / 
                            loadingProgress.expectedTotalBytes!
                        : null,
                    color: theme.colorScheme.primary,
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 60,
                        color: theme.colorScheme.error,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Gagal memuat gambar',
                        style: TextStyle(
                          color: theme.colorScheme.error,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Positioned(
            top: 16,
            left: 16,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _animal!.typeEmoji,
                style: TextStyle(fontSize: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecItem(String label, String value) {
    final theme = Theme.of(context);
    
    return Container(
      padding: EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: theme.dividerColor,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyLarge!.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyLarge!.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingView() {
    final theme = Theme.of(context);
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: theme.colorScheme.primary,
          ),
          SizedBox(height: 16),
          Text(
            'Memuat detail hewan...',
            style: theme.textTheme.bodyMedium!.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView() {
    final theme = Theme.of(context);
    
    return Center(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: theme.colorScheme.error.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  Icons.error_outline,
                  size: 50,
                  color: theme.colorScheme.error,
                ),
              ),
            ),
            SizedBox(height: 20),
            Text(
              'Terjadi Kesalahan',
              style: theme.textTheme.titleLarge!.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 12),
            Text(
              _error!,
              style: theme.textTheme.bodyMedium!.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadAnimal,
              icon: Icon(Icons.refresh, size: 20),
              label: Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotFoundView() {
    final theme = Theme.of(context);
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(
                Icons.search_off,
                size: 60,
                color: theme.colorScheme.primary.withOpacity(0.3),
              ),
            ),
          ),
          SizedBox(height: 24),
          Text(
            'Hewan tidak ditemukan',
            style: theme.textTheme.titleLarge!.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 12),
          Text(
            'Silakan coba lagi nanti',
            style: theme.textTheme.bodyMedium!.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
          SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => HomeScreen()),
                (route) => false,
              );
            },
            child: Text('Kembali ke Beranda'),
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
              padding: EdgeInsets.symmetric(horizontal: 40, vertical: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuantitySelector() {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.dividerColor,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Jumlah Pembelian',
            style: theme.textTheme.titleSmall!.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _quantity > 1
                      ? theme.colorScheme.primary.withOpacity(0.1)
                      : isDarkMode ? Color(0xFF2C2C2C) : Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _quantity > 1
                        ? theme.colorScheme.primary.withOpacity(0.3)
                        : isDarkMode ? Color(0xFF424242) : Color(0xFFEEEEEE),
                    width: 1,
                  ),
                ),
                child: IconButton(
                  icon: Icon(
                    Icons.remove,
                    size: 18,
                    color: _quantity > 1
                        ? theme.colorScheme.primary
                        : isDarkMode ? Color(0xFF757575) : Color(0xFFBDBDBD),
                  ),
                  onPressed: _quantity > 1
                      ? () {
                          setState(() {
                            _quantity--;
                          });
                        }
                      : null,
                  padding: EdgeInsets.zero,
                  constraints: BoxConstraints(),
                ),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    '$_quantity',
                    style: theme.textTheme.headlineSmall!.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _quantity < _animal!.stock
                      ? theme.colorScheme.primary.withOpacity(0.1)
                      : isDarkMode ? Color(0xFF2C2C2C) : Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _quantity < _animal!.stock
                        ? theme.colorScheme.primary.withOpacity(0.3)
                        : isDarkMode ? Color(0xFF424242) : Color(0xFFEEEEEE),
                    width: 1,
                  ),
                ),
                child: IconButton(
                  icon: Icon(
                    Icons.add,
                    size: 18,
                    color: _quantity < _animal!.stock
                        ? theme.colorScheme.primary
                        : isDarkMode ? Color(0xFF757575) : Color(0xFFBDBDBD),
                  ),
                  onPressed: _quantity < _animal!.stock
                      ? () {
                          setState(() {
                            _quantity++;
                          });
                        }
                      : null,
                  padding: EdgeInsets.zero,
                  constraints: BoxConstraints(),
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            'Maksimum: ${_animal!.stock}',
            style: theme.textTheme.bodySmall!.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }

  void _showOrderSuccess() {
    final theme = Theme.of(context);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: theme.colorScheme.onPrimary),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Order Berhasil!',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: theme.colorScheme.onPrimary,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Order Anda berhasil dibuat',
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.onPrimary.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: theme.colorScheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: _isLoading
          ? _buildLoadingView()
          : _error != null
              ? _buildErrorView()
              : _animal == null
                  ? _buildNotFoundView()
                  : CustomScrollView(
                      slivers: [
                        SliverAppBar(
                          expandedHeight: 300,
                          floating: false,
                          pinned: true,
                          backgroundColor: Colors.transparent,
                          flexibleSpace: FlexibleSpaceBar(
                            background: _buildAnimalImage(),
                          ),
                          leading: Container(
                            margin: EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.5),
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              icon: Icon(Icons.arrow_back, color: Colors.white),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ),
                          actions: [
                            Container(
                              margin: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.5),
                                shape: BoxShape.circle,
                              ),
                              child: IconButton(
                                icon: Icon(Icons.refresh, color: Colors.white),
                                onPressed: _loadAnimal,
                                tooltip: 'Refresh',
                              ),
                            ),
                          ],
                        ),
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Nama dan harga
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _animal!.name,
                                            style: theme.textTheme.headlineSmall!.copyWith(
                                              fontWeight: FontWeight.w700,
                                              color: theme.colorScheme.onSurface,
                                            ),
                                          ),
                                          SizedBox(height: 8),
                                          Text(
                                            _animal!.formattedPrice,
                                            style: theme.textTheme.headlineMedium!.copyWith(
                                              fontWeight: FontWeight.w800,
                                              color: theme.colorScheme.secondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: _animal!.stock > 0
                                            ? isDarkMode ? Color(0xFF1B5E20).withOpacity(0.3) : Color(0xFFE8F5E9)
                                            : isDarkMode ? Color(0xFF880E4F).withOpacity(0.3) : Color(0xFFFCE4EC),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: _animal!.stock > 0
                                              ? isDarkMode ? Color(0xFF4CAF50).withOpacity(0.5) : Color(0xFF4CAF50).withOpacity(0.3)
                                              : isDarkMode ? Color(0xFFE91E63).withOpacity(0.5) : Color(0xFFE91E63).withOpacity(0.3),
                                          width: 1,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.inventory,
                                            size: 14,
                                            color: _animal!.stock > 0
                                                ? isDarkMode ? Color(0xFF81C784) : Color(0xFF4CAF50)
                                                : isDarkMode ? Color(0xFFF48FB1) : Color(0xFFE91E63),
                                          ),
                                          SizedBox(width: 6),
                                          Text(
                                            _animal!.stock > 0
                                                ? '${_animal!.stock} Tersedia'
                                                : 'Habis',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: _animal!.stock > 0
                                                  ? isDarkMode ? Color(0xFF81C784) : Color(0xFF4CAF50)
                                                  : isDarkMode ? Color(0xFFF48FB1) : Color(0xFFE91E63),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                
                                SizedBox(height: 24),
                                
                                // Spesifikasi
                                Text(
                                  'Spesifikasi',
                                  style: theme.textTheme.titleLarge!.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                SizedBox(height: 16),
                                
                                Container(
                                  padding: EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: theme.cardColor,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: theme.dividerColor,
                                      width: 1,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      _buildSpecItem('Jenis', _animal!.type),
                                      _buildSpecItem('Usia', '${_animal!.age} tahun'),
                                      _buildSpecItem('Warna', _animal!.color),
                                      _buildSpecItem('Bentuk Tubuh', _animal!.body),
                                      _buildSpecItem('Berat', '${_animal!.weight} kg'),
                                      _buildSpecItem('Tinggi', '${_animal!.height} cm'),
                                    ],
                                  ),
                                ),
                                
                                SizedBox(height: 24),
                                
                                // Quantity selector (hanya jika stok tersedia)
                                if (_animal!.stock > 0) ...[
                                  _buildQuantitySelector(),
                                  SizedBox(height: 24),
                                  
                                  // Tombol Order
                                  SizedBox(
                                    width: double.infinity,
                                    height: 56,
                                    child: authProvider.isAuthenticated
                                        ? ElevatedButton(
                                            onPressed: _processOrder,
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: theme.colorScheme.primary,
                                              foregroundColor: theme.colorScheme.onPrimary,
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(16),
                                              ),
                                              elevation: 0,
                                            ),
                                            child: _isOrdering
                                                ? SizedBox(
                                                    width: 24,
                                                    height: 24,
                                                    child: CircularProgressIndicator(
                                                      color: theme.colorScheme.onPrimary,
                                                      strokeWidth: 2,
                                                    ),
                                                  )
                                                : Row(
                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                    children: [
                                                      Icon(Icons.shopping_bag, size: 22),
                                                      SizedBox(width: 12),
                                                      Text(
                                                        'Buat Order',
                                                        style: TextStyle(
                                                          fontSize: 16,
                                                          fontWeight: FontWeight.w700,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                          )
                                        : ElevatedButton(
                                            onPressed: () {
                                              Navigator.pushNamed(context, '/login');
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: theme.colorScheme.secondary,
                                              foregroundColor: theme.colorScheme.onSecondary,
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(16),
                                              ),
                                              elevation: 0,
                                            ),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Icon(Icons.login, size: 22),
                                                SizedBox(width: 12),
                                                Text(
                                                  'Login untuk Order',
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                  ),
                                ] else ...[
                                  // Jika stok habis
                                  Container(
                                    padding: EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: isDarkMode ? Color(0xFF880E4F).withOpacity(0.2) : Color(0xFFFFEBEE),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: isDarkMode ? Color(0xFFE91E63).withOpacity(0.5) : Color(0xFFE91E63).withOpacity(0.3),
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.error_outline,
                                          color: isDarkMode ? Color(0xFFF48FB1) : Color(0xFFE91E63),
                                          size: 24,
                                        ),
                                        SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            'Stok habis. Produk ini saat ini tidak tersedia.',
                                            style: TextStyle(
                                              color: isDarkMode ? Color(0xFFF48FB1) : Color(0xFFE91E63),
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                
                                SizedBox(height: 32),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
    );
  }
}