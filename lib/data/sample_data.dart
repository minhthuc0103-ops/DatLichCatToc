// Dịch vụ và thợ có sẵn ở lần mở app đầu tiên. Sau đó chủ tiệm tự sửa
// trong mục Quản lý.

import '../models/barber.dart';
import '../models/service.dart';

const sampleServices = [
  Service(
    id: 'cat',
    name: 'Cắt tóc nam',
    price: 80000,
    minutes: 30,
    description: 'Tư vấn kiểu theo khuôn mặt, cắt và sấy tạo kiểu.',
  ),
  Service(
    id: 'cat-goi',
    name: 'Cắt + gội',
    price: 120000,
    minutes: 45,
    description: 'Cắt tóc, gội đầu và sấy tạo kiểu.',
  ),
  Service(
    id: 'uon',
    name: 'Uốn tóc',
    price: 350000,
    minutes: 90,
    description: 'Uốn tạo nếp hoặc uốn phồng chân tóc.',
  ),
  Service(
    id: 'nhuom',
    name: 'Nhuộm tóc',
    price: 400000,
    minutes: 120,
    description: 'Nhuộm màu theo bảng màu của tiệm.',
  ),
];

const sampleBarbers = [
  Barber(id: 'tho-1', name: 'Thợ A', specialty: 'Fade, undercut'),
  Barber(id: 'tho-2', name: 'Thợ B', specialty: 'Uốn, tạo kiểu'),
  Barber(id: 'tho-3', name: 'Thợ C', specialty: 'Nhuộm màu'),
];
