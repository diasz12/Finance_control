package com.example.flutter_crash

import androidx.test.core.app.ActivityScenario
import androidx.test.core.app.ApplicationProvider
import androidx.test.espresso.Espresso.onView
import androidx.test.espresso.action.ViewActions.*
import androidx.test.espresso.assertion.ViewAssertions.matches
import androidx.test.espresso.matcher.ViewMatchers.*
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import androidx.test.uiautomator.UiDevice
import androidx.test.uiautomator.UiObject
import androidx.test.uiautomator.UiSelector
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith

@RunWith(AndroidJUnit4::class)
class MainActivityTest {

    private lateinit var device: UiDevice

    @Before
    fun setUp() {
        device = UiDevice.getInstance(InstrumentationRegistry.getInstrumentation())
    }

    @Test
    fun testAppLaunch() {
        // Launch the app
        ActivityScenario.launch(MainActivity::class.java)
        
        // Wait for app to load
        Thread.sleep(2000)
        
        // Verify app title is displayed
        onView(withText("Finance Control")).check(matches(isDisplayed()))
    }

    @Test
    fun testFinanceControlNavigation() {
        // Launch the app
        ActivityScenario.launch(MainActivity::class.java)
        
        // Wait for app to load
        Thread.sleep(2000)
        
        // Tap on "Controle Financeiro" button
        val financeControlButton = device.findObject(UiSelector().text("Controle Financeiro"))
        if (financeControlButton.exists()) {
            financeControlButton.click()
            Thread.sleep(1000)
            
            // Verify we're in the finance control page
            onView(withText("Controle Financeiro")).check(matches(isDisplayed()))
        }
    }

    @Test
    fun testExpenseFlow() {
        // Launch the app
        ActivityScenario.launch(MainActivity::class.java)
        
        // Wait for app to load
        Thread.sleep(2000)
        
        // Navigate to finance control
        val financeControlButton = device.findObject(UiSelector().text("Controle Financeiro"))
        if (financeControlButton.exists()) {
            financeControlButton.click()
            Thread.sleep(1000)
            
            // Tap on "Nova Despesa" tab
            val novaDespesaTab = device.findObject(UiSelector().text("Nova Despesa"))
            if (novaDespesaTab.exists()) {
                novaDespesaTab.click()
                Thread.sleep(1000)
                
                // Fill in the expense form
                val valorGastoField = device.findObject(UiSelector().text("Valor Gasto"))
                if (valorGastoField.exists()) {
                    valorGastoField.click()
                    device.text("50.00")
                    Thread.sleep(500)
                }
                
                val descricaoField = device.findObject(UiSelector().text("Descrição do Gasto"))
                if (descricaoField.exists()) {
                    descricaoField.click()
                    device.text("Teste TestLab")
                    Thread.sleep(500)
                }
                
                // Select category
                val categoriaSelector = device.findObject(UiSelector().text("Selecione uma categoria"))
                if (categoriaSelector.exists()) {
                    categoriaSelector.click()
                    Thread.sleep(500)
                    
                    val alimentacaoOption = device.findObject(UiSelector().text("Alimentação"))
                    if (alimentacaoOption.exists()) {
                        alimentacaoOption.click()
                        Thread.sleep(500)
                    }
                }
                
                // Save the expense
                val salvarButton = device.findObject(UiSelector().text("Salvar Despesa"))
                if (salvarButton.exists()) {
                    salvarButton.click()
                    Thread.sleep(2000)
                    
                    // Verify success dialog
                    onView(withText("Despesa Salva")).check(matches(isDisplayed()))
                }
            }
        }
    }

    @Test
    fun testCrashlyticsTest() {
        // Launch the app
        ActivityScenario.launch(MainActivity::class.java)
        
        // Wait for app to load
        Thread.sleep(2000)
        
        // Tap on "Teste Crashlytics" button
        val crashlyticsButton = device.findObject(UiSelector().text("Teste Crashlytics"))
        if (crashlyticsButton.exists()) {
            crashlyticsButton.click()
            Thread.sleep(1000)
            
            // Verify crash dialog appears
            onView(withText("Confirmar Crash")).check(matches(isDisplayed()))
            
            // Note: We don't actually trigger the crash in automated tests
            // as it would stop the test execution
        }
    }

    @Test
    fun testNavigationBack() {
        // Launch the app
        ActivityScenario.launch(MainActivity::class.java)
        
        // Wait for app to load
        Thread.sleep(2000)
        
        // Navigate to finance control
        val financeControlButton = device.findObject(UiSelector().text("Controle Financeiro"))
        if (financeControlButton.exists()) {
            financeControlButton.click()
            Thread.sleep(1000)
            
            // Verify we're in the finance control page
            onView(withText("Controle Financeiro")).check(matches(isDisplayed()))
            
            // Tap back button
            device.pressBack()
            Thread.sleep(1000)
            
            // Verify we're back to main screen
            onView(withText("Finance Control")).check(matches(isDisplayed()))
        }
    }
} 