import 'package:flutter/material.dart';
import 'package:swiper/models/active_subscription.dart';
import 'package:swiper/models/payment_result.dart';
import 'package:swiper/models/subscription.dart';
import 'package:swiper/repositories/profile/profile.dart';
import 'package:swiper/services/payment_service.dart';

class PaymentsHelper {
  final PaymentService _paymentService = PaymentService(profileStore);

  /// Получает список подписок через PaymentService
  Future<List<Subscription>> fetchSubscriptions() async {
    return await _paymentService.fetchSubscriptions();
  }

  /// Инициирует процесс активации подписки и обработку платежа
  Future<void> activateSubscription({
    required BuildContext context,
    required int subscriptionId,
  }) async {
    try {
      // 1) Проверяем, что у нас есть userInfo
      if (profileStore.userInfo == null) {
        // Если профиль ещё не загружен, показываем ошибку
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text("Информация о пользователе не загружена")),
        );
        return;
      }

      // 2) Получаем список подписок
      final List<Subscription> subscriptions =
          await _paymentService.fetchSubscriptions();

      // 3) Ищем нужную подписку
      Subscription? selectedSubscription;
      try {
        selectedSubscription = subscriptions.firstWhere(
          (sub) => sub.id == subscriptionId,
        );
      } catch (e) {
        selectedSubscription = null;
      }

      // Если подписка не найдена, сообщаем и выходим
      if (selectedSubscription == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Выбранная подписка не найдена")),
        );
        return;
      }

      // 4) Формируем orderId, сумму, телефон и т.д.
      final String orderId = "ORDER_${DateTime.now().millisecondsSinceEpoch}";
      final double amount = selectedSubscription.price;
      final String phone = await _getUserPhone();

      // 5) Пытаемся запустить оплату (или просто активируем без банка, если промо)
      try {
        final Map<String, dynamic>? paymentResult =
            await _paymentService.startPayment(
          orderId: orderId,
          amount: amount,
          description: "Оплата по подписке",
          phone: phone,
          customerKey: profileStore.userInfo!.id
              .toString(), // безопасно, т.к. проверили != null
          subscriptionId: subscriptionId.toString(),
        );

        if (paymentResult != null) {
          final PaymentResult result = PaymentResult.fromMap(paymentResult);

          switch (result.status) {
            case 'success':
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content:
                      Text("Платеж успешен! ID платежа: ${result.paymentId}"),
                ),
              );
              // Обновляем данные о подписке (получаем активную)
              await _updateActiveSubscription(context);
              break;

            case 'cancelled':
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Платеж был отменен.")),
              );
              break;

            case 'error':
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content:
                      Text("Ошибка при выполнении платежа: ${result.error}"),
                ),
              );
              break;

            default:
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Неизвестный статус платежа.")),
              );
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Платеж не был завершен.")),
          );
        }
      } catch (e) {
        debugPrint('Ошибка при активации подписки: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Ошибка при активации подписки: $e")),
        );
      }
    } catch (e) {
      debugPrint('Ошибка при получении подписок: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Ошибка при получении подписок: $e")),
      );
    }
  }

  /// Получение номера телефона пользователя
  Future<String> _getUserPhone() async {
    // TODO: Добавить в юзер инфо номер телефона
    // return await TokenStorage().getUserPhone();
    return "79001234567";
  }

  /// Обновляет информацию о активной подписке
  Future<void> _updateActiveSubscription(BuildContext context) async {
    try {
      final ActiveSubscription? activeSubscription =
          await _paymentService.getActiveSubscription();

      if (activeSubscription != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Подписка активирована успешно.")),
        );
        // Дополнительно: profileStore.updateActiveSubscription(activeSubscription);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text("Не удалось получить активную подписку.")),
        );
      }
    } catch (e) {
      debugPrint('Ошибка при обновлении подписки: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Ошибка при обновлении подписки: $e")),
      );
    }
  }
}
