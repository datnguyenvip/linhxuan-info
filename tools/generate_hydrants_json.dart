import 'dart:convert';
import 'dart:io';

import 'package:excel/excel.dart';

void main(List<String> args) {
  final excelPath = args.isNotEmpty
      ? args[0]
      : 'database/Danh_muc_du_lieu_Linh_Xuan_Smart_Map.xlsx';

  final outputPath = args.length > 1
      ? args[1]
      : 'assets/data/hydrants.json';

  final file = File(excelPath);
  if (!file.existsSync()) {
    throw Exception('Không tìm thấy file Excel: $excelPath');
  }

  final workbook = Excel.decodeBytes(file.readAsBytesSync());
  final sheet = workbook.tables['Tru_nuoc_chua_chay'];

  if (sheet == null) {
    throw Exception('Không tìm thấy sheet Tru_nuoc_chua_chay');
  }

  final rows = sheet.rows;
  if (rows.isEmpty) {
    throw Exception('Sheet Tru_nuoc_chua_chay đang trống');
  }

  final headers = rows.first
      .map((cell) => _cellText(cell).trim())
      .toList();

  final hydrants = <Map<String, dynamic>>[];

  for (var i = 1; i < rows.length; i++) {
    final row = rows[i];

    String read(String key, {String fallback = ''}) {
      final index = headers.indexOf(key);
      if (index < 0 || index >= row.length) return fallback;
      final value = _cellText(row[index]).trim();
      return value.isEmpty ? fallback : value;
    }

    final visible = read('hien_thi_tren_app', fallback: 'true').toLowerCase();
    if (visible == 'false' || visible == '0' || visible == 'no') continue;

    final code = read('ma_tru', fallback: read('id'));
    if (code.isEmpty) continue;

    final latitude = double.tryParse(read('latitude'));
    final longitude = double.tryParse(read('longitude'));

    if (latitude == null || longitude == null) {
      print('Bỏ qua $code vì thiếu tọa độ');
      continue;
    }

    final photos = [
      read('anh_hien_truong_1'),
      read('anh_hien_truong_2'),
      read('anh_hien_truong_3'),
    ].where((e) => e.isNotEmpty).toList();

    hydrants.add({
      'id': read('id', fallback: code),
      'code': code,
      'name': read('ten_hien_thi', fallback: code),
      'address': read('dia_chi', fallback: 'Chưa cập nhật'),
      'quarter': read('khu_pho', fallback: 'Chưa cập nhật'),
      'type': read('loai_tru', fallback: 'Chưa cập nhật'),
      'status': read('tinh_trang', fallback: 'Chưa cập nhật'),
      'priority': _priorityFromTask(read('viec_can_lam')),
      'latitude': latitude,
      'longitude': longitude,
      'managementUnit': read('don_vi_quan_ly', fallback: 'Chưa cập nhật'),
      'personInCharge': read('nguoi_phu_trach', fallback: 'Chưa cập nhật'),
      'phone': read('sdt_phu_trach', fallback: 'Chưa cập nhật'),
      'note': read('ghi_chu', fallback: 'Không có'),
      'photos': photos,
      'googleMapsUrl': read('google_maps_url'),
      'directionsUrl': read('chi_duong_url'),
      'updatedAt': read('cap_nhat_cuoi'),
    });
  }

  final outputFile = File(outputPath);
  outputFile.parent.createSync(recursive: true);

  const encoder = JsonEncoder.withIndent('  ');
  outputFile.writeAsStringSync(encoder.convert(hydrants));

  print('Đã tạo $outputPath');
  print('Số trụ nước: ${hydrants.length}');
}

String _cellText(Data? cell) {
  if (cell == null || cell.value == null) return '';
  return cell.value.toString();
}

String _priorityFromTask(String task) {
  final text = task.toLowerCase();

  if (text.contains('hư') ||
      text.contains('sửa') ||
      text.contains('khẩn') ||
      text.contains('nguy')) {
    return 'Cao';
  }

  if (text.contains('kiểm') ||
      text.contains('bảo trì') ||
      text.contains('theo dõi')) {
    return 'Trung bình';
  }

  return 'Thấp';
}