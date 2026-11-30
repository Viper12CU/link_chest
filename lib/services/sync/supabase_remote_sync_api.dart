// The typed table access API is still experimental.
// ignore_for_file: experimental_member_use

import 'package:link_chest/supabase_schema.g.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'remote_sync_api.dart';

/// Implementación de [RemoteSyncApi] sobre el cliente Supabase de la app.
class SupabaseRemoteSyncApi implements RemoteSyncApi {
  SupabaseRemoteSyncApi(this._client, {Duration? timeout})
    : _timeout = timeout ?? const Duration(seconds: 20);

  final SupabaseClient _client;
  final Duration _timeout;

  @override
  Future<void> upsertCategories(List<Map<String, dynamic>> rows) async {
    if (rows.isEmpty) return;
    await _client
        .table(Categories.table)
        .upsertAll(
          rows.map(_categoryInsert).toList(growable: false),
          onConflict: [Categories.id],
        )
        .timeout(_timeout);
  }

  @override
  Future<void> upsertLinks(List<Map<String, dynamic>> rows) async {
    if (rows.isEmpty) return;
    await _client
        .table(Links.table)
        .upsertAll(
          rows.map(_linkInsert).toList(growable: false),
          onConflict: [Links.id],
        )
        .timeout(_timeout);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchCategories({
    required String? updatedAt,
    required String? id,
    required int limit,
  }) async {
    final query = _client.table(Categories.table).select();
    final List<CategoriesRow> rows;
    if (updatedAt != null && id != null) {
      final at = DateTime.parse(updatedAt);
      rows = await query
          .where(
            Categories.updatedAt.gt(at) |
                (Categories.updatedAt.eq(at) & Categories.id.gt(id)),
          )
          .order(Categories.updatedAt.asc())
          .order(Categories.id.asc())
          .limit(limit)
          .timeout(_timeout);
    } else {
      rows = await query
          .order(Categories.updatedAt.asc())
          .order(Categories.id.asc())
          .limit(limit)
          .timeout(_timeout);
    }
    return rows.map((row) => row.toJson()).toList(growable: false);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchLinks({
    required String? updatedAt,
    required String? id,
    required int limit,
  }) async {
    final query = _client.table(Links.table).select();
    final List<LinksRow> rows;
    if (updatedAt != null && id != null) {
      final at = DateTime.parse(updatedAt);
      rows = await query
          .where(
            Links.updatedAt.gt(at) | (Links.updatedAt.eq(at) & Links.id.gt(id)),
          )
          .order(Links.updatedAt.asc())
          .order(Links.id.asc())
          .limit(limit)
          .timeout(_timeout);
    } else {
      rows = await query
          .order(Links.updatedAt.asc())
          .order(Links.id.asc())
          .limit(limit)
          .timeout(_timeout);
    }
    return rows.map((row) => row.toJson()).toList(growable: false);
  }

  CategoriesInsert _categoryInsert(Map<String, dynamic> row) {
    return CategoriesInsert(
      id: row['id'] as String,
      userId: row['user_id'] as String,
      title: row['title'] as String,
      icon: row['icon'] as String,
      color: row['color'] as String,
      isDefault: row['is_default'] as bool? ?? false,
      createdAt: _requiredDate(row['created_at']),
      deletedAt: _nullableDate(row['deleted_at']),
    );
  }

  LinksInsert _linkInsert(Map<String, dynamic> row) {
    return LinksInsert(
      id: row['id'] as String,
      userId: row['user_id'] as String,
      categoryId: row['category_id'] as String,
      status: LinksStatus.fromWire(row['status'] as String),
      title: row['title'] as String?,
      url: row['url'] as String?,
      description: row['description'] as String?,
      createdAt: _requiredDate(row['created_at']),
      deletedAt: _nullableDate(row['deleted_at']),
    );
  }

  static DateTime _requiredDate(Object? value) {
    if (value is DateTime) return value;
    return DateTime.parse(value as String);
  }

  static DateTime? _nullableDate(Object? value) {
    if (value == null) return null;
    return _requiredDate(value);
  }
}
