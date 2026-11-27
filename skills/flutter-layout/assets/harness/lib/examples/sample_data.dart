/// Dados fictícios dos exemplos. Valores chegam formatados, como do servidor.
library;

import 'package:material_ui/material_ui.dart';

import '../kit/kit.dart';

class Booking {
  const Booking(this.id, this.service, this.professional, this.date, this.price, this.status);
  final String id, service, professional, date, price, status;
}

/// Mapa único valor do contrato → apresentação. Valor desconhecido = sem chip.
const bookingStatuses = <String, StatusStyle>{
  'pending': StatusStyle(
    'Aguardando',
    AppTone.warning,
    Icons.schedule,
    meaning: 'O estabelecimento ainda não respondeu.',
    nextStep: 'Você será avisado da resposta.',
  ),
  'confirmed': StatusStyle(
    'Confirmado',
    AppTone.success,
    Icons.check_circle_outline,
    meaning: 'O horário está reservado.',
    nextStep: 'É só comparecer.',
  ),
  'cancelled': StatusStyle(
    'Cancelado',
    AppTone.neutral,
    Icons.block,
    meaning: 'O agendamento foi cancelado.',
    nextStep: 'O horário ficou livre.',
  ),
};

const sampleBookings = [
  Booking(
    '1',
    'Corte e barba com acabamento completo na navalha',
    'Marina Albuquerque de Vasconcelos',
    'Sex, 27 nov · 14:00',
    'R\$ 1.290,00',
    'pending',
  ),
  Booking('2', 'Manicure', 'Bruno Lima', 'Sáb, 28 nov · 09:30', 'R\$ 45,00', 'confirmed'),
];
