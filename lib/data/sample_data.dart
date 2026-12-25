// Dữ liệu mẫu để dựng giao diện. Thay bằng dữ liệu thật khi có backend.

import '../models/barber.dart';
import '../models/service.dart';

const sampleServices = [
  Service(id: 'cat', name: 'Cắt tóc nam', price: 80000, minutes: 30),
  Service(id: 'cat-goi', name: 'Cắt + gội', price: 120000, minutes: 45),
  Service(id: 'uon', name: 'Uốn tóc', price: 350000, minutes: 90),
  Service(id: 'nhuom', name: 'Nhuộm tóc', price: 400000, minutes: 120),
];

const sampleBarbers = [
  Barber(id: 'tho-1', name: 'Thợ A', specialty: 'Fade, undercut'),
  Barber(id: 'tho-2', name: 'Thợ B', specialty: 'Uốn, tạo kiểu'),
  Barber(id: 'tho-3', name: 'Thợ C', specialty: 'Nhuộm màu'),
];
