import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../config.dart';

class CategoriesScreen extends StatefulWidget {
  final String sessionId;
  final String month;
  const CategoriesScreen({
    super.key,
    required this.sessionId,
    required this.month,
  });

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  Map<String, dynamic>? _data;
  bool _isLoading = true;
  String? _error;

  static const _bucketOrder = ['leisure', 'drinks', 'food', 'necessities'];
  static const _bucketLabels = {
    'leisure': 'Leisure',
    'drinks': 'Drinks',
    'food': 'Food',
    'necessities': 'Necessities',
  };

  // Design tokens
  static const _bg = Color(0xFF0D0D0D);
  static const _surface = Color(0xFF1A1A1A);
  static const _orange = Color(0xFFFF6B00);
  static const _textPrimary = Color(0xFFFFFFFF);
  static const _textSecondary = Color(0xFF888888);
  static const _border = Color(0xFF2A2A2A);

  @override
  void initState() {
    super.initState();
    _fetchCategories();
  }

  Future<void> _fetchCategories() async {
    try {
      final response = await http.get(
        Uri.parse(
          '$baseUrl/categories?session_id=${widget.sessionId}&month=${widget.month}',
        ),
      );
      if (response.statusCode == 200) {
        setState(() {
          _data = jsonDecode(response.body);
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'Error: ${response.body}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Failed: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: _textPrimary, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Spending Categories',
          style: TextStyle(
            fontFamily: 'Lato',
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: _textPrimary,
            letterSpacing: 0.3,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _orange))
          : _error != null
          ? Center(
              child: Text(
                _error!,
                style: const TextStyle(
                  color: Colors.redAccent,
                  fontFamily: 'Lato',
                ),
              ),
            )
          : _buildBody(),
    );
  }

  Widget _buildBody() {
    final amounts = {
      for (final key in _bucketOrder)
        key: ((_data?[key]?['amount'] as num?) ?? 0).toDouble(),
    };
    final allZero = amounts.values.every((v) => v == 0);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.month,
            style: const TextStyle(
              fontFamily: 'Lato',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: _textSecondary,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          ..._bucketOrder.map((key) => _buildCategoryCard(key, amounts[key]!)),
          if (allZero) ...[
            const SizedBox(height: 8),
            Text(
              'No spending recorded for this month.',
              style: const TextStyle(
                fontFamily: 'Lato',
                fontSize: 12,
                color: _textSecondary,
              ),
            ),
          ],
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(String key, double amount) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _border, width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            _bucketLabels[key]!,
            style: const TextStyle(
              fontFamily: 'Lato',
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: _textPrimary,
            ),
          ),
          Text(
            '\$${amount.abs().toStringAsFixed(2)}',
            style: const TextStyle(
              fontFamily: 'Lato',
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: _orange,
            ),
          ),
        ],
      ),
    );
  }
}
