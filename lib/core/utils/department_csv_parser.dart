/// Pure CSV parsing and validation logic for department bulk import.
/// Extracted from the widget layer so it can be unit-tested independently.
library;

class DepartmentCsvRow {
  const DepartmentCsvRow({
    required this.id,
    required this.nameTr,
    required this.nameEn,
    this.error,
    this.isOverwrite = false,
  });

  final String id;
  final String nameTr;
  final String nameEn;
  final String? error;
  final bool isOverwrite;

  bool get isValid => error == null;
}

class DepartmentCsvParser {
  static final _idRegExp = RegExp(r'^[a-z][a-z0-9_]*$');

  /// Parses [rows] (already split by CSV library) into [DepartmentCsvRow] list.
  /// [existingIds] is used to flag overwrites.
  /// Skips header row if first cell equals "id" (case-insensitive).
  static List<DepartmentCsvRow> parse(
    List<List<dynamic>> rows, {
    Set<String> existingIds = const {},
  }) {
    if (rows.isEmpty) return [];

    final startIndex =
        rows.first.any((c) => c.toString().toLowerCase() == 'id') ? 1 : 0;

    final result = <DepartmentCsvRow>[];

    for (var i = startIndex; i < rows.length; i++) {
      final row = rows[i];
      final rowNum = i + 1;

      if (row.length < 3) {
        result.add(DepartmentCsvRow(
          id: row.isNotEmpty ? row[0].toString() : '',
          nameTr: row.length > 1 ? row[1].toString() : '',
          nameEn: row.length > 2 ? row[2].toString() : '',
          error: 'Row $rowNum: incomplete (expected 3 columns: id, name_tr, name_en)',
        ));
        continue;
      }

      final id = row[0].toString().trim();
      final nameTr = row[1].toString().trim();
      final nameEn = row[2].toString().trim();

      String? err;
      if (id.isEmpty) {
        err = 'Row $rowNum: id is empty';
      } else if (!_idRegExp.hasMatch(id)) {
        err = 'Row $rowNum: invalid id "$id" (use lowercase letters and underscores, e.g. dept_math)';
      } else if (nameTr.isEmpty) {
        err = 'Row $rowNum: name_tr is empty';
      } else if (nameEn.isEmpty) {
        err = 'Row $rowNum: name_en is empty';
      }

      final isOverwrite = err == null && existingIds.contains(id);

      result.add(DepartmentCsvRow(
        id: id,
        nameTr: nameTr,
        nameEn: nameEn,
        error: err,
        isOverwrite: isOverwrite,
      ));
    }

    return result;
  }
}
