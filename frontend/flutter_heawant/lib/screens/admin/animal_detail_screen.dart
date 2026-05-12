import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../providers/admin_provider.dart';
import '../../data/models/animal_model.dart';
import '../admin/orders_screen.dart';
import '../admin/chats_screen.dart';
import '../admin/profile_screen.dart';

class AnimalDetailScreen extends StatefulWidget {
  final int animalId;

  const AnimalDetailScreen({Key? key, required this.animalId}) : super(key: key);

  @override
  State<AnimalDetailScreen> createState() => _AnimalDetailScreenState();
}

class _AnimalDetailScreenState extends State<AnimalDetailScreen> {
  final _supabase = Supabase.instance.client;
  AnimalModel? _animal;
  bool _loading = false;
  bool _isEditing = false;
  bool _saving = false;
  int _selectedIndex = 0;

  // Form controllers
  final _nameController = TextEditingController();
  final _typeController = TextEditingController();
  final _ageController = TextEditingController();
  final _colorController = TextEditingController();
  final _bodyController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _imageUrlController = TextEditingController();

  // Form key
  final _formKey = GlobalKey<FormState>();

  // Dark theme colors
  final Color _primaryColor = Color(0xFF6366F1); // Indigo
  final Color _secondaryColor = Color(0xFF8B5CF6); // Violet
  final Color _darkBackground = Color(0xFF0F172A); // Dark blue/gray
  final Color _cardBackground = Color(0xFF1E293B);
  final Color _surfaceColor = Color(0xFF334155);
  final Color _textPrimary = Color(0xFFF1F5F9);
  final Color _textSecondary = Color(0xFF94A3B8);
  final Color _successColor = Color(0xFF10B981); // Emerald
  final Color _errorColor = Color(0xFFEF4444); // Red
  final Color _warningColor = Color(0xFFF59E0B); // Amber

  @override
  void initState() {
    super.initState();
    _loadAnimal();
  }

  Future<void> _loadAnimal() async {
    setState(() => _loading = true);
    try {
      final response = await _supabase
          .from('animals')
          .select()
          .eq('id', widget.animalId)
          .single();
      
      final animal = AnimalModel.fromJson(response);
      setState(() => _animal = animal);
      _fillForm(animal);
    } catch (e) {
      print('❌ Error load animal: $e');
    }
    setState(() => _loading = false);
  }

  void _fillForm(AnimalModel animal) {
    _nameController.text = animal.name;
    _typeController.text = animal.type;
    _ageController.text = animal.age.toString();
    _colorController.text = animal.color;
    _bodyController.text = animal.body;
    _weightController.text = animal.weight.toString();
    _heightController.text = animal.height.toString();
    _priceController.text = animal.price.toString();
    _stockController.text = animal.stock.toString();
    _imageUrlController.text = animal.imageUrl ?? '';
  }

  Future<void> _updateAnimal() async {
    if (_animal == null) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    
    final updatedAnimal = AnimalModel(
      id: _animal!.id,
      name: _nameController.text.trim(),
      type: _typeController.text.trim(),
      age: int.tryParse(_ageController.text) ?? 0,
      color: _colorController.text.trim(),
      body: _bodyController.text.trim(),
      weight: double.tryParse(_weightController.text) ?? 0,
      height: double.tryParse(_heightController.text) ?? 0,
      price: double.tryParse(_priceController.text) ?? 0,
      stock: int.tryParse(_stockController.text) ?? 0,
      imageUrl: _imageUrlController.text.trim().isNotEmpty ? _imageUrlController.text.trim() : null,
      createdAt: _animal!.createdAt,
      updatedAt: DateTime.now(),
    );

    try {
      final adminProvider = Provider.of<AdminProvider>(context, listen: false);
      await adminProvider.updateAnimal(widget.animalId, updatedAnimal);
      await _loadAnimal();
      setState(() => _isEditing = false);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Data hewan berhasil diperbarui'),
          backgroundColor: _successColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } catch (e) {
      print('❌ Error update animal: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui data: $e'),
          backgroundColor: _errorColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
    setState(() => _saving = false);
  }

  Future<void> _deleteAnimal() async {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: _cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: _errorColor.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    Icons.warning_amber_rounded,
                    size: 36,
                    color: _errorColor,
                  ),
                ),
              ),
              SizedBox(height: 20),
              Text(
                'Hapus Hewan?',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: _textPrimary,
                ),
              ),
              SizedBox(height: 12),
              Text(
                'Data hewan akan dihapus permanen dan tidak dapat dikembalikan.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  color: _textSecondary,
                ),
              ),
              SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _textSecondary,
                        side: BorderSide(color: _surfaceColor),
                        backgroundColor: _surfaceColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(
                        'Batal',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(context);
                        try {
                          final adminProvider = Provider.of<AdminProvider>(context, listen: false);
                          await adminProvider.deleteAnimal(widget.animalId);
                          
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Hewan berhasil dihapus'),
                              backgroundColor: _successColor,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          );
                          Navigator.pop(context);
                        } catch (e) {
                          print('❌ Error deleting animal: $e');
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Gagal menghapus hewan: $e'),
                              backgroundColor: _errorColor,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _errorColor,
                        foregroundColor: _textPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 14),
                        elevation: 0,
                      ),
                      child: Text(
                        'Hapus',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onBottomNavTapped(int index) {
    setState(() => _selectedIndex = index);
    switch (index) {
      case 0:
        Navigator.pop(context);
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

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: _primaryColor,
          ),
          SizedBox(height: 16),
          Text(
            'Memuat detail hewan...',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 14,
              color: _textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotFoundState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: _errorColor.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  Icons.error_outline_rounded,
                  size: 50,
                  color: _errorColor,
                ),
              ),
            ),
            SizedBox(height: 20),
            Text(
              'Hewan tidak ditemukan',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: _textPrimary,
              ),
            ),
            SizedBox(height: 12),
            Text(
              'ID hewan tidak valid atau telah dihapus',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                color: _textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loadAnimal,
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryColor,
                foregroundColor: _textPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                elevation: 0,
              ),
              child: Text(
                'Coba Lagi',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    return Container(
      width: double.infinity,
      height: 240,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: _cardBackground,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: _animal!.imageUrl != null && _animal!.imageUrl!.isNotEmpty
          ? ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                children: [
                  Image.network(
                    _animal!.imageUrl!,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Center(
                        child: CircularProgressIndicator(
                          color: _primaryColor,
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return _buildNoImagePlaceholder();
                    },
                  ),
                  // Gradient overlay
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withOpacity(0.6),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 16,
                    left: 16,
                    child: Text(
                      _animal!.name,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: _textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            )
          : _buildNoImagePlaceholder(),
    );
  }

  Widget _buildNoImagePlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: _primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(color: _primaryColor.withOpacity(0.3), width: 2),
            ),
            child: Center(
              child: Icon(
                Icons.pets_outlined,
                size: 40,
                color: _primaryColor,
              ),
            ),
          ),
          SizedBox(height: 12),
          Text(
            'Tidak ada gambar',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 14,
              color: _textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStockBadge() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: _animal!.stock > 0 
            ? _successColor.withOpacity(0.15) 
            : _errorColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: _animal!.stock > 0 
              ? _successColor.withOpacity(0.3) 
              : _errorColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 20,
            color: _animal!.stock > 0 ? _successColor : _errorColor,
          ),
          SizedBox(width: 10),
          Text(
            _animal!.stock > 0 ? '${_animal!.stock} Tersedia' : 'Stok Habis',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
              fontSize: 16,
              color: _animal!.stock > 0 ? _successColor : _errorColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormFields() {
    return Column(
      children: [
        // Row 1: Nama dan Jenis
        Row(
          children: [
            Expanded(
              child: _buildFormField(
                'Nama Hewan',
                _nameController,
                Icons.title_outlined,
                _primaryColor,
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: _buildFormField(
                'Jenis',
                _typeController,
                Icons.category_outlined,
                _secondaryColor,
              ),
            ),
          ],
        ),
        SizedBox(height: 20),
        
        // Row 2: Usia dan Warna
        Row(
          children: [
            Expanded(
              child: _buildFormField(
                'Usia (tahun)',
                _ageController,
                Icons.calendar_today_outlined,
                _warningColor,
                keyboardType: TextInputType.number,
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: _buildFormField(
                'Warna',
                _colorController,
                Icons.color_lens_outlined,
                Color(0xFFEC4899), // Pink
              ),
            ),
          ],
        ),
        SizedBox(height: 20),
        
        // Deskripsi Fisik
        _buildFormField(
          'Deskripsi Fisik',
          _bodyController,
          Icons.description_outlined,
          Color(0xFF14B8A6), // Teal
          maxLines: 3,
        ),
        SizedBox(height: 20),
        
        // Row 3: Berat dan Tinggi
        Row(
          children: [
            Expanded(
              child: _buildFormField(
                'Berat (kg)',
                _weightController,
                Icons.scale_outlined,
                Color(0xFFF97316), // Orange
                keyboardType: TextInputType.numberWithOptions(decimal: true),
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: _buildFormField(
                'Tinggi (cm)',
                _heightController,
                Icons.height_outlined,
                Color(0xFF06B6D4), // Cyan
                keyboardType: TextInputType.numberWithOptions(decimal: true),
              ),
            ),
          ],
        ),
        SizedBox(height: 20),
        
        // Row 4: Harga dan Stok
        Row(
          children: [
            Expanded(
              child: _buildFormField(
                'Harga (Rp)',
                _priceController,
                Icons.attach_money_outlined,
                _successColor,
                keyboardType: TextInputType.number,
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: _buildFormField(
                'Stok',
                _stockController,
                Icons.inventory_2_outlined,
                _primaryColor,
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        SizedBox(height: 20),
        
        // URL Gambar
        _buildFormField(
          'URL Gambar',
          _imageUrlController,
          Icons.link_outlined,
          Color(0xFF8B5CF6), // Violet
          hintText: 'https://example.com/image.jpg',
        ),
      ],
    );
  }

  Widget _buildFormField(
    String label,
    TextEditingController controller,
    IconData icon,
    Color iconColor, {
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? hintText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w500,
            fontSize: 15,
            color: _textSecondary,
          ),
        ),
        SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: _cardBackground,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: TextFormField(
            controller: controller,
            enabled: _isEditing,
            keyboardType: keyboardType,
            maxLines: maxLines,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 16,
              color: _isEditing ? _textPrimary : _textSecondary,
            ),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: TextStyle(
                fontFamily: 'Poppins',
                color: _textSecondary.withOpacity(0.5),
              ),
              filled: true,
              fillColor: _cardBackground,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: _surfaceColor, width: 1),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: _surfaceColor, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: iconColor, width: 2),
              ),
              prefixIcon: Container(
                width: 56,
                child: Center(
                  child: Icon(
                    icon,
                    size: 22,
                    color: iconColor,
                  ),
                ),
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: maxLines > 1 ? 16 : 0,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMetadataSection() {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _cardBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _surfaceColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _primaryColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Icon(
                    Icons.info_outline_rounded,
                    size: 22,
                    color: _primaryColor,
                  ),
                ),
              ),
              SizedBox(width: 12),
              Text(
                'Informasi Sistem',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                  color: _textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          Divider(color: _surfaceColor, height: 1),
          SizedBox(height: 16),
          _buildMetaItem('ID Hewan', '${_animal!.id}', Icons.fingerprint_outlined),
          SizedBox(height: 16),
          _buildMetaItem('Dibuat', _formatDateTime(_animal!.createdAt), Icons.calendar_today_outlined),
          SizedBox(height: 16),
          _buildMetaItem('Diupdate', _formatDateTime(_animal!.updatedAt), Icons.update_outlined),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildMetaItem(String label, String value, IconData icon) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _surfaceColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Icon(
              icon,
              size: 18,
              color: _textSecondary,
            ),
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: _textSecondary,
                ),
              ),
              SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: _textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: _cardBackground,
            border: Border.all(color: _surfaceColor, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 16,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _saving ? null : _updateAnimal,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryColor,
                      foregroundColor: _textPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    child: _saving
                        ? SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: _textPrimary,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.save_outlined, size: 24),
                              SizedBox(width: 12),
                              Text(
                                'Simpan Perubahan',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: OutlinedButton(
                    onPressed: _saving
                        ? null
                        : () {
                            setState(() => _isEditing = false);
                            _fillForm(_animal!);
                          },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _textSecondary,
                      side: BorderSide(color: _surfaceColor),
                      backgroundColor: _surfaceColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.close_outlined, size: 24),
                        SizedBox(width: 12),
                        Text(
                          'Batal Edit',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 16),
                Divider(color: _surfaceColor, height: 1),
                SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: OutlinedButton(
                    onPressed: _saving ? null : _deleteAnimal,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _errorColor,
                      side: BorderSide(color: _errorColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.delete_outline_rounded, size: 24),
                        SizedBox(width: 12),
                        Text(
                          'Hapus Hewan',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _darkBackground,
      appBar: AppBar(
        backgroundColor: _cardBackground,
        elevation: 0,
        automaticallyImplyLeading: true,
        leading: IconButton(
          icon: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _surfaceColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.arrow_back_rounded,
              color: _textPrimary,
              size: 22,
            ),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [_primaryColor, _secondaryColor],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Icon(
                  Icons.pets_outlined,
                  size: 24,
                  color: _textPrimary,
                ),
              ),
            ),
            SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isEditing ? 'Edit Hewan' : 'Detail Hewan',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    fontSize: 20,
                    color: _textPrimary,
                  ),
                ),
                if (_animal != null && !_isEditing)
                  Text(
                    _animal!.name,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: _textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ],
        ),
        actions: [
          if (_animal != null && !_saving)
            Container(
              margin: EdgeInsets.only(right: 8),
              child: IconButton(
                icon: Container(
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _isEditing 
                        ? _errorColor.withOpacity(0.15) 
                        : _primaryColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _isEditing ? Icons.close_outlined : Icons.edit_outlined,
                    size: 22,
                    color: _isEditing ? _errorColor : _primaryColor,
                  ),
                ),
                onPressed: () {
                  if (_isEditing) {
                    setState(() => _isEditing = false);
                    _fillForm(_animal!);
                  } else {
                    setState(() => _isEditing = true);
                  }
                },
                tooltip: _isEditing ? 'Batal Edit' : 'Edit Hewan',
              ),
            ),
        ],
        bottom: _saving
            ? PreferredSize(
                preferredSize: Size.fromHeight(2),
                child: LinearProgressIndicator(
                  color: _primaryColor,
                  backgroundColor: _primaryColor.withOpacity(0.1),
                ),
              )
            : null,
      ),
      body: _loading
          ? _buildLoadingState()
          : _animal == null
              ? _buildNotFoundState()
              : SingleChildScrollView(
                  padding: EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        _buildImageSection(),
                        SizedBox(height: 24),
                        _buildStockBadge(),
                        SizedBox(height: 32),
                        _buildFormFields(),
                        SizedBox(height: 32),
                        if (!_isEditing) _buildMetadataSection(),
                        SizedBox(height: 32),
                        if (_isEditing) _buildActionButtons(),
                        SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: _cardBackground,
          border: Border(top: BorderSide(color: _surfaceColor, width: 1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 20,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onBottomNavTapped,
          backgroundColor: Colors.transparent,
          selectedItemColor: _primaryColor,
          unselectedItemColor: _textSecondary,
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
              icon: Container(
                padding: EdgeInsets.all(8),
                decoration: _selectedIndex == 0
                    ? BoxDecoration(
                        color: _primaryColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      )
                    : null,
                child: Icon(
                  Icons.pets_outlined,
                  size: 24,
                ),
              ),
              label: 'Hewan',
            ),
            BottomNavigationBarItem(
              icon: Container(
                padding: EdgeInsets.all(8),
                decoration: _selectedIndex == 1
                    ? BoxDecoration(
                        color: _primaryColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      )
                    : null,
                child: Icon(
                  Icons.shopping_bag_outlined,
                  size: 24,
                ),
              ),
              label: 'Order',
            ),
            BottomNavigationBarItem(
              icon: Container(
                padding: EdgeInsets.all(8),
                decoration: _selectedIndex == 2
                    ? BoxDecoration(
                        color: _primaryColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      )
                    : null,
                child: Icon(
                  Icons.chat_outlined,
                  size: 24,
                ),
              ),
              label: 'Chat',
            ),
            BottomNavigationBarItem(
              icon: Container(
                padding: EdgeInsets.all(8),
                decoration: _selectedIndex == 3
                    ? BoxDecoration(
                        color: _primaryColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      )
                    : null,
                child: Icon(
                  Icons.person_outline,
                  size: 24,
                ),
              ),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}