import '../models/contact.dart';
import '../models/loan.dart';

DateTime _day(int offset) {
  final t = DateTime.now();
  return DateTime(t.year, t.month, t.day + offset);
}

final seedContacts = <Contact>[
  const Contact(
    id: 'c1',
    name: 'Михайло Шевченко',
    phone: '+380 67 123 45 67',
    email: 'mykhailo.s@example.com',
    note: "Сусід, 3-й під'їзд",
  ),
  const Contact(id: 'c2', name: 'Марта Бондар', phone: '+380 63 222 33 44'),
  const Contact(id: 'c3', name: 'Володимир Дмитрук', phone: '+380 50 111 22 33'),
  const Contact(id: 'c4', name: 'Оксана Кравченко', phone: '+380 97 555 66 77'),
  const Contact(id: 'c5', name: 'Сергій Ткач', phone: '+380 68 444 55 66'),
  const Contact(
    id: 'c6',
    name: 'Софія Романюк',
    phone: '+380 50 765 43 21',
    note: 'Колега з роботи',
  ),
];

final seedLoans = <Loan>[
  Loan(
    id: 'l1',
    title: 'Дриль Bosch PSB 500',
    category: LoanCategory.tools,
    direction: LoanDirection.lent,
    contactId: 'c1',
    issueDate: _day(-9),
    dueDate: _day(-3),
    note: 'Разом із набором свердел (8 шт.)',
  ),
  Loan(
    id: 'l2',
    title: '«Тіні забутих предків»',
    category: LoanCategory.books,
    direction: LoanDirection.lent,
    contactId: 'c2',
    issueDate: _day(-10),
    dueDate: _day(3),
  ),
  Loan(
    id: 'l3',
    title: 'Фотоапарат Canon',
    category: LoanCategory.electronics,
    direction: LoanDirection.borrowed,
    contactId: 'c3',
    issueDate: _day(-4),
    dueDate: _day(6),
  ),
  Loan(
    id: 'l4',
    title: 'Намет Quechua 2',
    category: LoanCategory.outdoor,
    direction: LoanDirection.lent,
    contactId: 'c5',
    issueDate: _day(-2),
    dueDate: _day(11),
    note: 'Чохол і кілочки в комплекті',
  ),
  Loan(
    id: 'l5',
    title: 'Геймпад',
    category: LoanCategory.games,
    direction: LoanDirection.lent,
    contactId: 'c3',
    issueDate: _day(-1),
    dueDate: _day(16),
  ),
  Loan(
    id: 'l6',
    title: 'Парасолька',
    category: LoanCategory.other,
    direction: LoanDirection.lent,
    contactId: 'c2',
    issueDate: _day(-1),
    dueDate: _day(21),
  ),
  Loan(
    id: 'l7',
    title: 'Драбина 3 м',
    category: LoanCategory.tools,
    direction: LoanDirection.lent,
    contactId: 'c1',
    issueDate: _day(-100),
    dueDate: _day(-90),
    returnedAt: _day(-91),
  ),
  Loan(
    id: 'l8',
    title: 'Подовжувач 5 м',
    category: LoanCategory.electronics,
    direction: LoanDirection.lent,
    contactId: 'c1',
    issueDate: _day(-160),
    dueDate: _day(-150),
    returnedAt: _day(-152),
  ),
];

