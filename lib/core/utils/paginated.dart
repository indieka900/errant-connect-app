List<Map<String, dynamic>> parsePaginatedList(dynamic data) {
  if (data is List) {
    return data.cast<Map<String, dynamic>>();
  }
  if (data is Map<String, dynamic>) {
    final inner = data['data'];
    if (inner is List) return inner.cast<Map<String, dynamic>>();
  }
  return [];
}
