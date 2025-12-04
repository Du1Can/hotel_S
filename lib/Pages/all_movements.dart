import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:hotel_sinahi/utils/themes/theme.dart';
import '../Providers/inventory_provider.dart';
import '../Models/movement.dart';

class AllMovementsScreen extends StatefulWidget {
  const AllMovementsScreen({super.key});

  @override
  State<AllMovementsScreen> createState() => _AllMovementsScreenState();
}

class _AllMovementsScreenState extends State<AllMovementsScreen> {
  String _filterType = 'Todos'; // Todos, ENTRADA, SALIDA

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<InventoryProvider>().loadAllMovements();
    });
  }

  List<Movement> _getFilteredMovements(List<Movement> movements) {
    if (_filterType == 'Todos') return movements;
    return movements.where((m) => m.type == _filterType).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.beigeLight,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Todos los movimientos',
          style: context.textStyles.titleLarge,
        ),
      ),
      body: Consumer<InventoryProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final movements = _getFilteredMovements(provider.recentMovements);

          return Column(
            children: [
              // Filters
              Container(
                padding: const EdgeInsets.all(16),
                color: AppColors.white,
                child: Row(
                  children: [
                    Expanded(
                      child: _FilterChip(
                        label: 'Todos',
                        isSelected: _filterType == 'Todos',
                        onTap: () => setState(() => _filterType = 'Todos'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _FilterChip(
                        label: 'Entradas',
                        isSelected: _filterType == 'ENTRADA',
                        color: AppColors.success,
                        onTap: () => setState(() => _filterType = 'ENTRADA'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _FilterChip(
                        label: 'Salidas',
                        isSelected: _filterType == 'SALIDA',
                        color: AppColors.error,
                        onTap: () => setState(() => _filterType = 'SALIDA'),
                      ),
                    ),
                  ],
                ),
              ),

              // Movements List
              Expanded(
                child: movements.isEmpty
                    ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.inbox_outlined,
                        size: 80,
                        color: AppColors.textDisabled,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No hay movimientos',
                        style: context.textStyles.bodyLarge?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                )
                    : RefreshIndicator(
                  onRefresh: () => provider.loadAllMovements(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: movements.length,
                    itemBuilder: (context, index) {
                      final movement = movements[index];
                      return _MovementCard(movement: movement);
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color? color;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final chipColor = color ?? AppColors.greenDark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? chipColor : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? chipColor : AppColors.textDisabled.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: context.textStyles.labelLarge?.copyWith(
            color: isSelected ? AppColors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _MovementCard extends StatelessWidget {
  final Movement movement;

  const _MovementCard({required this.movement});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Icon
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: (movement.isEntry ? AppColors.success : AppColors.error)
                  .withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              movement.isEntry ? Icons.arrow_downward : Icons.arrow_upward,
              color: movement.isEntry ? AppColors.success : AppColors.error,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movement.productName,
                  style: context.textStyles.labelLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  movement.timeAgo,
                  style: context.textStyles.bodySmall,
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('dd/MM/yyyy - HH:mm').format(movement.timestamp),
                  style: context.textStyles.labelSmall?.copyWith(
                    color: AppColors.textDisabled,
                  ),
                ),
              ],
            ),
          ),

          // Badge and quantity
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: (movement.isEntry ? AppColors.success : AppColors.error)
                      .withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  movement.type,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: movement.isEntry ? AppColors.success : AppColors.error,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${movement.isEntry ? '+' : '-'}${movement.quantity}',
                style: context.textStyles.titleMedium?.copyWith(
                  color: movement.isEntry ? AppColors.success : AppColors.error,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}