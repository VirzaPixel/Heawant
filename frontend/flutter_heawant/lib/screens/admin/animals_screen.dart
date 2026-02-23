import 'package:flutter/material.dart';
import '../../data/services/api_service.dart';
import '../../data/models/animal_model.dart';
import '../../core/constants/app_constants.dart';
import 'animal_detail_screen.dart';
import 'add_edit_animal_screen.dart';
import '../admin/orders_screen.dart';
import '../admin/profile_screen.dart';
import '../admin/chats_screen.dart';
import '../admin/ktp_verification_list_screen.dart';

class AnimalsScreen extends StatefulWidget {
  const AnimalsScreen({Key? key}) : super(key: key);

  @override
  State<AnimalsScreen> createState() => _AnimalsScreenState();
}

class _AnimalsScreenState extends State<AnimalsScreen> {
  final ApiService _api = ApiService();
  List<AnimalModel> _animals = [];
  bool _loading = false;
  String? _error;
  int _selectedIndex = 0;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadAnimals();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadAnimals() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final animals = await _api.getAnimals();
      setState(() => _animals = animals);
    } catch (e) {
      print('Error: $e');
      setState(() => _error = 'Gagal memuat data hewan');
    }
    setState(() => _loading = false);
  }

  void _navigateToAddAnimal() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditAnimalScreen(),
      ),
    ).then((value) {
      if (value == true) {
        _loadAnimals();
      }
    });
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                color: Color(0xFF1E1E2E), // Dark blue-grey
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFF2196F3).withOpacity(0.2),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Center(
                child: Icon(
                  Icons.pets_outlined,
                  size: 60,
                  color: Color(0xFF64B5F6), // Light blue
                ),
              ),
            ),
            SizedBox(height: 24),
            Text(
              'Belum Ada Hewan',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                fontFamily: 'Poppins',
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Tambahkan hewan kurban pertama Anda',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFFB0B0B0), // Light grey
                fontFamily: 'Poppins',
              ),
            ),
            SizedBox(height: 32),
            ElevatedButton(
              onPressed: _navigateToAddAnimal,
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF2196F3),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                elevation: 2,
                shadowColor: Color(0xFF2196F3).withOpacity(0.3),
              ),
              child: Text(
                'Tambah Hewan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Poppins',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Color(0xFF2C1A1A), // Dark red background
                shape: BoxShape.circle,
                border: Border.all(
                  color: Color(0xFFF44336).withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Center(
                child: Icon(
                  Icons.error_outline_rounded,
                  size: 48,
                  color: Color(0xFFF44336),
                ),
              ),
            ),
            SizedBox(height: 20),
            Text(
              'Terjadi Kesalahan',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                fontFamily: 'Poppins',
              ),
            ),
            SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Text(
                _error!,
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFFB0B0B0),
                  fontFamily: 'Poppins',
                ),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loadAnimals,
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF2196F3),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
              child: Text(
                'Coba Lagi',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Poppins',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: Color(0xFF2196F3),
            strokeWidth: 3,
          ),
          SizedBox(height: 16),
          Text(
            'Memuat data hewan...',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFFB0B0B0),
              fontFamily: 'Poppins',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimalCard(AnimalModel animal) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Color(0xFF1E1E2E), // Dark card background
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: Color(0xFF2D2D3D), // Dark border
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AnimalDetailScreen(animalId: animal.id),
              ),
            );
          },
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Gambar Hewan
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Color(0xFF2D2D3D), // Darker grey for image bg
                  ),
                  child: animal.imageUrl == null || animal.imageUrl!.isEmpty
                      ? Center(
                          child: Icon(
                            Icons.pets_outlined,
                            size: 40,
                            color: Color(0xFF2196F3).withOpacity(0.3),
                          ),
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            animal.imageUrl!.startsWith('http')
                                ? animal.imageUrl!
                                : '${AppConstants.baseUrl}${animal.imageUrl!.startsWith('/') ? animal.imageUrl! : '/${animal.imageUrl!}'}',
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                decoration: BoxDecoration(
                                  color: Color(0xFF2D2D3D),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Center(
                                  child: CircularProgressIndicator(
                                    value: loadingProgress.expectedTotalBytes !=
                                            null
                                        ? loadingProgress
                                                .cumulativeBytesLoaded /
                                            loadingProgress.expectedTotalBytes!
                                        : null,
                                    color: Color(0xFF2196F3),
                                    strokeWidth: 2,
                                  ),
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                decoration: BoxDecoration(
                                  color: Color(0xFF2D2D3D),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Center(
                                  child: Icon(
                                    Icons.broken_image_outlined,
                                    color: Color(0xFF2196F3).withOpacity(0.3),
                                    size: 40,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                ),

                SizedBox(width: 16),

                // Info Hewan
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header dengan tipe dan nama
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Color(0xFF0D47A1)
                                  .withOpacity(0.3), // Dark blue
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              animal.typeEmoji,
                              style: TextStyle(fontSize: 16),
                            ),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  animal.name,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                    fontFamily: 'Poppins',
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                SizedBox(height: 2),
                                Text(
                                  animal.type,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFFB0B0B0),
                                    fontFamily: 'Poppins',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 10),

                      // Harga
                      Text(
                        animal.formattedPrice,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color:
                              Color(0xFF66BB6A), // Light green for dark theme
                          fontFamily: 'Poppins',
                        ),
                      ),

                      SizedBox(height: 12),

                      // Spesifikasi dalam Wrap
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          _buildSpecItem(
                            Icons.scale_outlined,
                            '${animal.weight} kg',
                            Color(0xFF64B5F6), // Light blue
                          ),
                          _buildSpecItem(
                            Icons.height_outlined,
                            '${animal.height} cm',
                            Color(0xFF64B5F6),
                          ),
                          _buildSpecItem(
                            Icons.cake_outlined,
                            '${animal.age} thn',
                            Color(0xFF64B5F6),
                          ),
                        ],
                      ),

                      SizedBox(height: 12),

                      // Stock Status
                      Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: animal.stock > 0
                              ? Color(0xFF1B5E20).withOpacity(0.3) // Dark green
                              : Color(0xFF880E4F).withOpacity(0.3), // Dark red
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.inventory_2_outlined,
                              size: 14,
                              color: animal.stock > 0
                                  ? Color(0xFF81C784) // Light green
                                  : Color(0xFFF48FB1), // Light red/pink
                            ),
                            SizedBox(width: 6),
                            Text(
                              animal.stock > 0
                                  ? '${animal.stock} Tersedia'
                                  : 'Stok Habis',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: animal.stock > 0
                                    ? Color(0xFF81C784)
                                    : Color(0xFFF48FB1),
                                fontFamily: 'Poppins',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSpecItem(IconData icon, String text, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12,
            color: color,
          ),
          SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: color,
              fontFamily: 'Poppins',
            ),
          ),
        ],
      ),
    );
  }

  void _onBottomNavTapped(int index) {
    setState(() => _selectedIndex = index);
    switch (index) {
      case 0:
        break;
      case 1:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => OrdersScreen()),
        ).then((_) => setState(() => _selectedIndex = 0));
        break;
      case 2:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => AdminChatsScreen()),
        ).then((_) => setState(() => _selectedIndex = 0));
        break;
      case 3:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ProfileScreen()),
        ).then((_) => setState(() => _selectedIndex = 0));
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF121212), // Dark background
      appBar: AppBar(
        backgroundColor: Color(0xFF1E1E2E), // Dark app bar
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF1976D2),
                    Color(0xFF2196F3)
                  ], // Darker to lighter blue
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: Icon(
                  Icons.pets_rounded,
                  size: 24,
                  color: Colors.white,
                ),
              ),
            ),
            SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kelola Hewan',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    fontFamily: 'Poppins',
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Admin Dashboard',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFFB0B0B0),
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 4),
            child: IconButton(
              icon: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Color(0xFF2D2D3D),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Icon(
                    Icons.verified_user_rounded,
                    size: 22,
                    color: Color(0xFF66BB6A), // Green for verification
                  ),
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const KtpVerificationListScreen(),
                  ),
                );
              },
              tooltip: 'Verifikasi KTP',
            ),
          ),
          Padding(
            padding: EdgeInsets.only(right: 8),
            child: IconButton(
              icon: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Color(0xFF2D2D3D),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Icon(
                    Icons.refresh_rounded,
                    size: 22,
                    color: Color(0xFF64B5F6),
                  ),
                ),
              ),
              onPressed: _loadAnimals,
              tooltip: 'Refresh Data',
            ),
          ),
        ],
        bottom: _loading
            ? PreferredSize(
                preferredSize: Size.fromHeight(2),
                child: Container(
                  height: 2,
                  color: Color(0xFF2D2D3D),
                  child: LinearProgressIndicator(
                    color: Color(0xFF2196F3),
                    backgroundColor: Colors.transparent,
                  ),
                ),
              )
            : null,
      ),
      body: _loading
          ? _buildLoadingState()
          : _error != null
              ? _buildErrorState()
              : _animals.isEmpty
                  ? _buildEmptyState()
                  : RefreshIndicator(
                      onRefresh: _loadAnimals,
                      color: Color(0xFF2196F3),
                      backgroundColor: Color(0xFF121212),
                      child: ListView.builder(
                        controller: _scrollController,
                        padding: EdgeInsets.all(16),
                        itemCount: _animals.length,
                        itemBuilder: (context, index) {
                          return _buildAnimalCard(_animals[index]);
                        },
                      ),
                    ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAddAnimal,
        backgroundColor: Color(0xFF2196F3),
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(Icons.add_rounded),
        tooltip: 'Tambah Hewan Baru',
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Color(0xFF2D2D3D),
              width: 1,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onBottomNavTapped,
          backgroundColor: Color(0xFF1E1E2E),
          selectedItemColor: Color(0xFF64B5F6), // Light blue
          unselectedItemColor: Color(0xFF757575), // Medium grey
          selectedLabelStyle: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            fontFamily: 'Poppins',
          ),
          unselectedLabelStyle: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            fontFamily: 'Poppins',
          ),
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          items: [
            BottomNavigationBarItem(
              icon: Icon(Icons.pets_outlined, size: 24),
              activeIcon: Icon(Icons.pets_rounded, size: 24),
              label: 'Hewan',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.shopping_bag_outlined, size: 24),
              activeIcon: Icon(Icons.shopping_bag_rounded, size: 24),
              label: 'Order',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.chat_outlined, size: 24),
              activeIcon: Icon(Icons.chat_rounded, size: 24),
              label: 'Chat',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline, size: 24),
              activeIcon: Icon(Icons.person_rounded, size: 24),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
