import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_provider.dart';
import '../../data/models/animal_model.dart';

class AddEditAnimalScreen extends StatefulWidget {
  final AnimalModel? animal;
  final bool isEditMode;

  const AddEditAnimalScreen({Key? key, this.animal}) 
    : isEditMode = animal != null,
      super(key: key);

  @override
  State<AddEditAnimalScreen> createState() => _AddEditAnimalScreenState();
}

class _AddEditAnimalScreenState extends State<AddEditAnimalScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;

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

  @override
  void initState() {
    super.initState();
    if (widget.isEditMode && widget.animal != null) {
      _fillForm(widget.animal!);
    }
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

  Future<void> _saveAnimal() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final animal = AnimalModel(
      id: widget.isEditMode ? widget.animal!.id : 0,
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
      createdAt: widget.isEditMode ? widget.animal!.createdAt : DateTime.now(),
      updatedAt: DateTime.now(),
    );

    try {
      final adminProvider = Provider.of<AdminProvider>(context, listen: false);
      
      if (widget.isEditMode) {
        await adminProvider.updateAnimal(animal.id, animal);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hewan berhasil diperbarui'),
            backgroundColor: _successColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      } else {
        await adminProvider.createAnimal(animal);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hewan berhasil ditambahkan'),
            backgroundColor: _successColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
      
      Navigator.pop(context, true);
    } catch (e) {
      print('❌ Error save animal: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan data: $e'),
          backgroundColor: _errorColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Widget _buildFormField(
    String label,
    TextEditingController controller,
    IconData icon,
    Color iconColor, {
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? hintText,
    String? Function(String?)? validator,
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
            keyboardType: keyboardType,
            maxLines: maxLines,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 16,
              color: _textPrimary,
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
            validator: validator,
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
        leading: Container(
          margin: EdgeInsets.only(left: 8),
          child: IconButton(
            icon: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _surfaceColor,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                Icons.arrow_back_rounded,
                color: _textPrimary,
                size: 22,
              ),
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: Container(
          padding: EdgeInsets.only(left: 4),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [_primaryColor, _secondaryColor],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: _primaryColor.withOpacity(0.3),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    widget.isEditMode ? Icons.edit_rounded : Icons.add_rounded,
                    size: 24,
                    color: _textPrimary,
                  ),
                ),
              ),
              SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    widget.isEditMode ? 'Edit Hewan' : 'Tambah Hewan',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w700,
                      fontSize: 20,
                      color: _textPrimary,
                      height: 1.2,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    widget.isEditMode ? 'Perbarui data hewan' : 'Tambahkan hewan baru',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      color: _textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          Container(
            margin: EdgeInsets.only(right: 12),
            child: IconButton(
              icon: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _saving ? _surfaceColor : _successColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: _saving ? null : [
                    BoxShadow(
                      color: _successColor.withOpacity(0.2),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: _saving
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: _textSecondary,
                          ),
                        )
                      : Icon(
                          Icons.save_rounded,
                          size: 22,
                          color: _successColor,
                        ),
                ),
              ),
              onPressed: _saving ? null : _saveAnimal,
              tooltip: 'Simpan',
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
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Info
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _cardBackground,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _surfaceColor, width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 16,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: _primaryColor.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          widget.isEditMode ? Icons.edit_note_rounded : Icons.add_circle_outline_rounded,
                          size: 28,
                          color: _primaryColor,
                        ),
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        widget.isEditMode 
                          ? 'Perbarui data hewan dengan informasi terbaru'
                          : 'Isi formulir di bawah untuk menambahkan hewan baru',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 15,
                          color: _textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              SizedBox(height: 24),
              
              // Form Title
              Container(
                padding: EdgeInsets.only(left: 8, bottom: 12),
                child: Text(
                  'Informasi Hewan',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: _textPrimary,
                  ),
                ),
              ),
              
              // Form Fields
              // Row 1: Nama dan Jenis
              Row(
                children: [
                  Expanded(
                    child: _buildFormField(
                      'Nama Hewan',
                      _nameController,
                      Icons.title_outlined,
                      _primaryColor,
                      hintText: 'Contoh: Kambing Jawa Super',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Nama wajib diisi';
                        }
                        return null;
                      },
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: _buildFormField(
                      'Jenis Hewan',
                      _typeController,
                      Icons.category_outlined,
                      _secondaryColor,
                      hintText: 'kambing, sapi, atau domba',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Jenis wajib diisi';
                        }
                        return null;
                      },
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
                      hintText: '2',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Usia wajib diisi';
                        }
                        final age = int.tryParse(value);
                        if (age == null || age <= 0) {
                          return 'Usia harus angka positif';
                        }
                        return null;
                      },
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: _buildFormField(
                      'Warna',
                      _colorController,
                      Icons.color_lens_outlined,
                      Color(0xFFEC4899), // Pink
                      hintText: 'Contoh: Coklat Putih',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Warna wajib diisi';
                        }
                        return null;
                      },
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
                hintText: 'Contoh: Besar, Berisi, Sehat',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Deskripsi wajib diisi';
                  }
                  return null;
                },
              ),
              
              SizedBox(height: 24),
              
              // Spesifikasi Title
              Container(
                padding: EdgeInsets.only(left: 8, bottom: 12),
                child: Text(
                  'Spesifikasi',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: _textPrimary,
                  ),
                ),
              ),
              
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
                      hintText: '38.5',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Berat wajib diisi';
                        }
                        final weight = double.tryParse(value);
                        if (weight == null || weight <= 0) {
                          return 'Berat harus angka positif';
                        }
                        return null;
                      },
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
                      hintText: '75',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Tinggi wajib diisi';
                        }
                        final height = double.tryParse(value);
                        if (height == null || height <= 0) {
                          return 'Tinggi harus angka positif';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              
              SizedBox(height: 24),
              
              // Harga & Stok Title
              Container(
                padding: EdgeInsets.only(left: 8, bottom: 12),
                child: Text(
                  'Harga & Stok',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: _textPrimary,
                  ),
                ),
              ),
              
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
                      hintText: '2850000',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Harga wajib diisi';
                        }
                        final price = double.tryParse(value);
                        if (price == null || price <= 0) {
                          return 'Harga harus angka positif';
                        }
                        return null;
                      },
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
                      hintText: '6',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Stok wajib diisi';
                        }
                        final stock = int.tryParse(value);
                        if (stock == null || stock < 0) {
                          return 'Stok harus angka positif';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              
              SizedBox(height: 24),
              
              // Media Title
              Container(
                padding: EdgeInsets.only(left: 8, bottom: 12),
                child: Text(
                  'Media',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: _textPrimary,
                  ),
                ),
              ),
              
              // URL Gambar
              _buildFormField(
                'URL Gambar',
                _imageUrlController,
                Icons.link_outlined,
                Color(0xFF8B5CF6), // Violet
                hintText: 'https://example.com/image.jpg',
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    if (!value.startsWith('http')) {
                      return 'URL harus diawali dengan http:// atau https://';
                    }
                  }
                  return null;
                },
              ),
              
              SizedBox(height: 8),
              
              Container(
                padding: EdgeInsets.only(left: 12),
                child: Text(
                  'Biarkan kosong jika tidak ada gambar',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    color: _textSecondary,
                  ),
                ),
              ),
              
              SizedBox(height: 32),
              
              // Action Buttons Container
              Container(
                padding: EdgeInsets.all(20),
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
                  children: [
                    // Simpan Button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _saving ? null : _saveAnimal,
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
                                  Icon(Icons.save_rounded, size: 24),
                                  SizedBox(width: 12),
                                  Text(
                                    widget.isEditMode ? 'Simpan Perubahan' : 'Tambah Hewan',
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
                    
                    // Batal Button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: OutlinedButton(
                        onPressed: _saving
                            ? null
                            : () => Navigator.pop(context),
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
                            Icon(Icons.close_rounded, size: 24),
                            SizedBox(width: 12),
                            Text(
                              'Batal',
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
              
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}