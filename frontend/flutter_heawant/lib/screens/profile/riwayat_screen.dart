import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/order_provider.dart';
import '../../data/models/order_model.dart';
import '../../l10n/app_localizations.dart'; // IMPORT INI

class RiwayatScreen extends StatefulWidget {
  @override
  _RiwayatScreenState createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  TimeFilter _selectedFilter = TimeFilter.all;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    if (orderProvider.orders.isEmpty) {
      orderProvider.loadMyOrders();
    }
  }

  List<OrderModel> _filterOrders(List<OrderModel> orders) {
    // Filter berdasarkan status riwayat (accepted, rejected, cancelled)
    var filteredOrders = orders.where((order) =>
      order.status == OrderStatus.accepted ||
      order.status == OrderStatus.rejected ||
      order.status == OrderStatus.cancelled
    ).toList();

    // Filter berdasarkan waktu
    final now = DateTime.now();
    switch (_selectedFilter) {
      case TimeFilter.today:
        final today = DateTime(now.year, now.month, now.day);
        filteredOrders = filteredOrders.where((order) =>
          order.createdAt.isAfter(today)
        ).toList();
        break;
      case TimeFilter.thisWeek:
        final weekAgo = now.subtract(Duration(days: 7));
        filteredOrders = filteredOrders.where((order) =>
          order.createdAt.isAfter(weekAgo)
        ).toList();
        break;
      case TimeFilter.thisMonth:
        final monthAgo = DateTime(now.year, now.month - 1, now.day);
        filteredOrders = filteredOrders.where((order) =>
          order.createdAt.isAfter(monthAgo)
        ).toList();
        break;
      case TimeFilter.all:
        break;
    }

    // Urutkan dari yang terbaru
    filteredOrders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    
    return filteredOrders;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final loc = AppLocalizations.of(context); // TAMBAH INI
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          loc.translate('history'), // UBAH
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 20,
            fontFamily: 'Poppins',
            color: theme.appBarTheme.foregroundColor,
          ),
        ),
        backgroundColor: theme.appBarTheme.backgroundColor,
        foregroundColor: theme.appBarTheme.foregroundColor,
        elevation: 3,
        shadowColor: Colors.black.withOpacity(0.1),
        centerTitle: false,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () {
              Provider.of<OrderProvider>(context, listen: false).loadMyOrders();
            },
            tooltip: loc.translate('refresh'), // UBAH
          ),
        ],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(16),
          ),
        ),
      ),
      body: Consumer<OrderProvider>(
        builder: (context, orderProvider, child) {
          if (orderProvider.isLoading && orderProvider.orders.isEmpty) {
            return Center(
              child: CircularProgressIndicator(
                color: theme.colorScheme.primary,
              ),
            );
          }

          if (orderProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: theme.colorScheme.error,
                  ),
                  SizedBox(height: 16),
                  Text(
                    orderProvider.error!,
                    style: TextStyle(
                      fontSize: 16,
                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                      fontFamily: 'Poppins',
                    ),
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => orderProvider.loadMyOrders(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                    ),
                    child: Text(loc.translate('tryAgain')), // UBAH
                  ),
                ],
              ),
            );
          }

          final historyOrders = _filterOrders(orderProvider.orders);

          return RefreshIndicator(
            onRefresh: () => orderProvider.loadMyOrders(),
            color: theme.colorScheme.primary,
            backgroundColor: theme.cardColor,
            child: ListView(
              padding: EdgeInsets.all(16),
              children: [
                _buildHistoryList(historyOrders, theme, isDarkMode, loc),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHistoryList(List<OrderModel> orders, ThemeData theme, bool isDarkMode, AppLocalizations loc) {
    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(height: 50),
            Icon(
              Icons.history,
              size: 64,
              color: theme.colorScheme.onSurface.withOpacity(0.4),
            ),
            SizedBox(height: 16),
            Text(
              loc.translate('noTransactionHistory'), // UBAH
              style: TextStyle(
                fontSize: 16,
                color: theme.colorScheme.onSurface.withOpacity(0.6),
                fontFamily: 'Poppins',
              ),
            ),
            Text(
              loc.translate('transactionWillAppear'), // UBAH
              style: TextStyle(
                fontSize: 14,
                color: theme.colorScheme.onSurface.withOpacity(0.5),
                fontFamily: 'Poppins',
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header dengan filter
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              loc.translate('allTransactions'), // UBAH
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
                fontFamily: 'Poppins',
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(isDarkMode ? 0.2 : 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Text(
                '${orders.length} ${loc.translate('transactions')}', // UBAH
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.primary,
                  fontFamily: 'Poppins',
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 16),
        
        // Quick filter chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildQuickFilterChip(loc.translate('all'), TimeFilter.all, theme, isDarkMode, loc), // UBAH
              SizedBox(width: 8),
              _buildQuickFilterChip(loc.translate('today'), TimeFilter.today, theme, isDarkMode, loc), // UBAH
              SizedBox(width: 8),
              _buildQuickFilterChip(loc.translate('thisWeek'), TimeFilter.thisWeek, theme, isDarkMode, loc), // UBAH
              SizedBox(width: 8),
              _buildQuickFilterChip(loc.translate('thisMonth'), TimeFilter.thisMonth, theme, isDarkMode, loc), // UBAH
            ],
          ),
        ),
        SizedBox(height: 16),
        
        // List transaksi
        ListView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: orders.length,
          itemBuilder: (context, index) {
            final order = orders[index];
            return _buildHistoryCard(order, theme, isDarkMode, loc);
          },
        ),
      ],
    );
  }

  Widget _buildQuickFilterChip(String label, TimeFilter filter, ThemeData theme, bool isDarkMode, AppLocalizations loc) {
    final isSelected = _selectedFilter == filter;
    
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w500,
          color: isSelected ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface,
        ),
      ),
      selected: isSelected,
      onSelected: (_) {
        setState(() {
          _selectedFilter = filter;
        });
      },
      backgroundColor: isDarkMode ? theme.colorScheme.surface : theme.colorScheme.surface.withOpacity(0.5),
      selectedColor: theme.colorScheme.primary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }

  Widget _buildHistoryCard(OrderModel order, ThemeData theme, bool isDarkMode, AppLocalizations loc) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Card(
      margin: EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      color: theme.cardColor,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header dengan order ID dan tanggal
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${loc.translate('order')}-${order.id.toString().padLeft(4, '0')}', // UBAH
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.primary,
                    fontFamily: 'Poppins',
                  ),
                ),
                Text(
                  order.formattedDate,
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            
            // Daftar item
            ...order.orderItems.map((orderItem) => Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      '${orderItem.animal.name} × ${orderItem.quantity}',
                      style: TextStyle(
                        fontSize: 14,
                        color: theme.colorScheme.onSurface,
                        fontFamily: 'Poppins',
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(width: 8),
                  Text(
                    currencyFormat.format(orderItem.animal.price * orderItem.quantity),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ],
              ),
            )).toList(),
            
            Divider(height: 24, color: theme.dividerColor),
            
            // Footer dengan total dan status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loc.translate('total'), // UBAH
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.colorScheme.onSurface.withOpacity(0.6),
                        fontFamily: 'Poppins',
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      currencyFormat.format(order.totalAmount),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.primary,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: order.statusColor.withOpacity(isDarkMode ? 0.2 : 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: order.statusColor.withOpacity(isDarkMode ? 0.3 : 0.2),
                    ),
                  ),
                  child: Text(
                    _getStatusText(order.status, loc), // UBAH
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: order.statusColor,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getStatusText(OrderStatus status, AppLocalizations loc) {
    switch (status) {
      case OrderStatus.cancelled:
        return loc.translate('orderStatus.cancelled'); // UBAH
      case OrderStatus.rejected:
        return loc.translate('orderStatus.rejected'); // UBAH
      case OrderStatus.accepted:
        return loc.translate('orderStatus.accepted'); // UBAH
      default:
        return loc.translate('status'); // UBAH
    }
  }
}

enum TimeFilter {
  all,
  today,
  thisWeek,
  thisMonth,
}