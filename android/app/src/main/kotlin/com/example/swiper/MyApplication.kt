//// android/app/src/main/kotlin/com/example/swiper/MyApplication.kt
//
//package com.example.swiper
//
//import android.app.Application
//import ru.tinkoff.acquiring.sdk.AcquiringSdk
//import ru.tinkoff.acquiring.sdk.utils.keycreators.KeyCreator
//
//class MyApplication : Application() {
//    lateinit var tinkoffAcquiring: AcquiringSdk
//
//    override fun onCreate() {
//        super.onCreate()
//        // Инициализация AcquiringSdk
//        tinkoffAcquiring = AcquiringSdk(
//            terminalKey = "ВАШ_TERMINAL_KEY",
//            keyCreator = KeyCreator.create("ВАШ_PUBLIC_KEY")
//        )
//    }
//}
