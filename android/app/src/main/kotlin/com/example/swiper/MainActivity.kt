package com.example.swiper

import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import android.os.Bundle
import android.util.Log
import android.widget.Toast
import androidx.activity.result.ActivityResultLauncher
import androidx.annotation.NonNull
import io.appmetrica.analytics.AppMetrica
import io.appmetrica.analytics.AppMetricaConfig
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import ru.tinkoff.acquiring.sdk.TinkoffAcquiring
import ru.tinkoff.acquiring.sdk.models.enums.Tax
import ru.tinkoff.acquiring.sdk.models.enums.Taxation
import ru.tinkoff.acquiring.sdk.models.options.screen.PaymentOptions
import ru.tinkoff.acquiring.sdk.redesign.mainform.MainFormLauncher
import ru.tinkoff.acquiring.sdk.utils.Money
import ru.tinkoff.acquiring.sdk.models.ReceiptFfd105
import ru.tinkoff.acquiring.sdk.models.Item105

class MainActivity : FlutterFragmentActivity() {
	private val CHANNEL = "com.example.swiper/payment"
	private var paymentResultCallback: MethodChannel.Result? = null

	private val TERMINAL_KEY: String by lazy {
		BuildConfig.TINKOFF_TERMINAL_KEY
	}

	private val PUBLIC_KEY: String by lazy {
		BuildConfig.TINKOFF_PUBLIC_KEY
	}

	private val tinkoffAcquiring: TinkoffAcquiring by lazy {
		TinkoffAcquiring(
			context = this,
			terminalKey = TERMINAL_KEY,
			publicKey = PUBLIC_KEY
		)
	}

	// Зарегистрированный ActivityResultLauncher для обычных платежей
	private lateinit var mainFormLauncher: ActivityResultLauncher<MainFormLauncher.StartData>

	override fun onCreate(savedInstanceState: Bundle?) {
		super.onCreate(savedInstanceState)
		val config = AppMetricaConfig.newConfigBuilder("00ccf0d9-1712-4466-9660-191f9feefa2e").build()
		AppMetrica.activate(this, config)
		createNotificationChannel()
	}

	private fun createNotificationChannel() {
		if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
			val channel = NotificationChannel(
				"default_channel_id",
				"Default Channel",
				NotificationManager.IMPORTANCE_DEFAULT
			)
			channel.description = "Default channel for notifications"
			val notificationManager = getSystemService(NotificationManager::class.java)
			notificationManager?.createNotificationChannel(channel)
			Log.d("MainActivity", "Notification channel created")
		}
	}

	override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
		super.configureFlutterEngine(flutterEngine)

		mainFormLauncher = registerForActivityResult(MainFormLauncher.Contract, ::handlePaymentResult)

		MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
			Log.d("MainActivity", "Received method call: ${call.method} with arguments: ${call.arguments}")
			when (call.method) {
				"startPayment" -> {
					val paymentIdString = call.argument<String>("paymentId")
					val orderId = call.argument<String>("orderId")
					val amountString = call.argument<String>("amount")
					val description = call.argument<String>("description")
					val customerKey = call.argument<String>("customerKey")
					val subscriptionId = call.argument<String>("subscriptionId")
					val phone = call.argument<String>("phone")

					val paymentId = paymentIdString?.toLongOrNull()
					val amount = amountString?.toDoubleOrNull()

					Log.d(
						"MainActivity",
						"startPayment called with paymentId=$paymentId, orderId=$orderId, amount=$amount, description=$description, customerKey=$customerKey, subscriptionId=$subscriptionId, phone=$phone"
					)

					if (
						paymentId != null &&
						orderId != null &&
						amount != null &&
						description != null &&
						customerKey != null &&
						subscriptionId != null &&
						phone != null
					) {
						startPayment(
							paymentId,
							orderId,
							amount,
							description,
							customerKey,
							subscriptionId,
							phone,
							result
						)
					} else {
						Log.e("MainActivity", "startPayment: Invalid arguments")
						result.error("INVALID_ARGUMENTS", "Отсутствуют необходимые параметры", null)
					}
				}
				else -> {
					Log.w("MainActivity", "Method not implemented: ${call.method}")
					result.notImplemented()
				}
			}
		}
	}

	private fun startPayment(
		paymentId: Long,
		orderId: String,
		amount: Double,
		description: String,
		customerKey: String,
		subscriptionId: String,
		phone: String,
		result: MethodChannel.Result
	) {
		paymentResultCallback = result

		// Создаём PaymentOptions для обычного платежа
		val paymentOptions = createRegularPaymentOptions(
			orderId = orderId,
			amount = amount,
			description = description,
			customerKey = customerKey,
			phone = phone,
			subscriptionId = subscriptionId
		).apply {
			this.paymentId = paymentId
		}

		Log.d("MainActivity", "Regular PaymentOptions created: $paymentOptions")

		val startData = MainFormLauncher.StartData(
			paymentOptions = paymentOptions
		)

		Log.d("MainActivity", "Launching MainFormLauncher with StartData: $startData")

		mainFormLauncher.launch(startData)
	}

	private fun createRegularPaymentOptions(
		orderId: String,
		amount: Double,
		description: String,
		customerKey: String,
		phone: String,
		subscriptionId: String
	): PaymentOptions {
		val tinkoffAmount = Money.ofRubles(amount)
		val priceInMinorUnits: Long = (amount * 100).toLong()
		val quantity = 1.0
		val amountInMinorUnits: Long = (priceInMinorUnits * quantity).toLong()

		val receipt = ReceiptFfd105.receipt105(Taxation.OSN) {
			this.phone = phone

			addItems(
				Item105(
					name = "Подписка VIP",
					price = priceInMinorUnits,
					quantity = quantity,
					tax = Tax.VAT_0,
					amount = amountInMinorUnits
				)
			)
		}

		val paymentOptions = PaymentOptions().setOptions {
			setTerminalParams(
				terminalKey = TERMINAL_KEY,
				publicKey = PUBLIC_KEY
			)
			orderOptions {
				this.orderId = orderId
				this.amount = tinkoffAmount
				this.receipt = receipt
				this.description = description
				this.recurrentPayment = false
				this.additionalData = mapOf(
					"SubscriptionId" to subscriptionId,
					"UserId" to customerKey
				)
			}
			customerOptions {
				this.customerKey = customerKey
			}
			featuresOptions {
				useSecureKeyboard = true
			}
		}

		Log.d("MainActivity", "Regular PaymentOptions set: $paymentOptions")

		return paymentOptions
	}

	/**
	 * Обработка результата платежа через MainFormLauncher
	 */
	private fun handlePaymentResult(result: MainFormLauncher.Result) {
		Log.d("MainActivity", "handlePaymentResult called with result: $result")
		when (result) {
			MainFormLauncher.Canceled -> {
				Log.d("MainActivity", "Payment was canceled by the user.")
				// Пользователь отменил платеж
				paymentResultCallback?.success(mapOf("status" to "cancelled"))
				Toast.makeText(this, "Отменено", Toast.LENGTH_LONG).show()
			}

			is MainFormLauncher.Error -> {
				Log.e("MainActivity", "Payment error: ${result.error.message}, Code: ${result.errorCode}")
				// Произошла ошибка при оплате
				paymentResultCallback?.error(
					"PAYMENT_FAILED",
					"Ошибка: ${result.error.message} Код: ${result.errorCode}",
					null
				)
				Toast.makeText(
					this,
					"Ошибка: ${result.error.message} Код: ${result.errorCode}",
					Toast.LENGTH_LONG
				).show()
			}

			is MainFormLauncher.Success -> {
				Log.d(
					"MainActivity",
					"Payment successful: paymentId=${result.paymentId}, cardId=${result.cardId}, rebillId=${result.rebillId}"
				)
				// Платеж успешно выполнен
				paymentResultCallback?.success(
					mapOf(
						"status" to "success",
						"paymentId" to result.paymentId,
						"cardId" to result.cardId,
						"rebillId" to result.rebillId
					)
				)
				Toast.makeText(
					this,
					"Платеж выполнен успешно. paymentId = ${result.paymentId}",
					Toast.LENGTH_LONG
				).show()
			}
		}
		paymentResultCallback = null
	}
}
