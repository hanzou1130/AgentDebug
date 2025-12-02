/*******************************************************************************
 * @file    system_rh850f1kms1.c
 * @brief   RH850F1KMS-1 System Initialization Implementation
 * @target  RH850F1KMS-1
 * @author  Auto-generated
 * @date    2025-11-30
 ******************************************************************************/

/*******************************************************************************
 * Includes
 ******************************************************************************/
#include "system_rh850f1kms1.h"

/*******************************************************************************
 * Global Variables
 ******************************************************************************/

/**
 * @brief System Core Clock Frequency (Hz)
 */
uint32_t SystemCoreClock = MAIN_OSC_FREQ;

/*******************************************************************************
 * Private Function Prototypes
 ******************************************************************************/
static void Clock_Init(void);
static void Port_Init(void);
static void WDT_Stop(void);
static void Protected_Write(volatile uint32_t *preg, volatile uint32_t *pstatus, uint32_t value);

/*******************************************************************************
 * Public Functions
 ******************************************************************************/

/**
 * @brief  Initialize the system
 * @note   This function sets up the clock system and peripherals
 * @param  None
 * @retval None
 */
void SystemInit(void)
{
    /* Stop watchdog timer */
    WDT_Stop();

    /* Initialize clock system */
    Clock_Init();

    /* Initialize ports */
    Port_Init();

    /* Update SystemCoreClock variable */
    SystemCoreClockUpdate();
}

/**
 * @brief  Update SystemCoreClock variable
 * @note   Updates the SystemCoreClock with current core clock frequency
 * @param  None
 * @retval None
 */
void SystemCoreClockUpdate(void)
{
    /* Check current clock source */
    uint32_t clk_src = CKSC_CPUCLKS_ACT & 0x03;

    switch (clk_src)
    {
        case 0x00:  /* Main oscillator */
            SystemCoreClock = MAIN_OSC_FREQ;
            break;

        case 0x01:  /* PLL */
            SystemCoreClock = PLL_FREQ;
            break;

        default:
            SystemCoreClock = MAIN_OSC_FREQ;
            break;
    }
}

/**
 * @brief  Hardware initialization hook
 * @note   Called from startup code before main()
 * @param  None
 * @retval None
 */
void hdwinit(void)
{
    /* Call SystemInit */
    SystemInit();
}

/*******************************************************************************
 * Private Functions
 ******************************************************************************/

/**
 * @brief  Initialize clock system
 * @note   Configures main oscillator and PLL for 120MHz operation
 * @param  None
 * @retval None
 */
static void Clock_Init(void)
{
    /* Step 1: Start Main Oscillator */
    /* Set stabilization time */
    Protected_Write(&MOSCST, &PROTS1, MOSC_STAB_TIME);

    /* Enable main oscillator */
    Protected_Write(&MOSCE, &PROTS1, 0x01);

    /* Wait for main oscillator to stabilize */
    while ((MOSCS & 0x04) == 0)
    {
        /* Wait for MOSCSTPM bit */
    }

    /* Step 2: Configure and Start PLL */
    /* Configure PLL (16MHz * 15 / 2 = 120MHz) */
    {
        uint32_t pll_config = ((PLL_MR & 0x3F) << 0) | ((PLL_NR & 0x3F) << 8);
        Protected_Write(&PLLC, &PROTS1, pll_config);
    }

    /* Enable PLL */
    Protected_Write(&PLLE, &PROTS1, 0x01);

    /* Wait for PLL to stabilize */
    while ((PLLS & 0x04) == 0)
    {
        /* Wait for PLLSTPM bit */
    }

    /* Step 3: Switch CPU clock to PLL */
    Protected_Write(&CKSC_CPUCLKS_CTL, &PROTS1, 0x01);

    /* Wait for clock switch to complete */
    while ((CKSC_CPUCLKS_ACT & 0x03) != 0x01)
    {
        /* Wait for clock switch */
    }
}

/**
 * @brief  Initialize port pins
 * @note   Configures unused pins to reduce power consumption
 * @param  None
 * @retval None
 */
static void Port_Init(void)
{
    /* Configure unused ports as input with pull-down */
    /* This is a placeholder - actual port configuration depends on hardware */

    /* Example: Configure Port 0 */
    /* P0    = 0x0000;  // Output data register */
    /* PM0   = 0xFFFF;  // Port mode register (all input) */
    /* PMC0  = 0x0000;  // Port mode control (all GPIO) */
    /* PIPC0 = 0x0000;  // Port IP control (all GPIO) */
}

/**
 * @brief  Stop watchdog timer
 * @note   Disables the watchdog timer
 * @param  None
 * @retval None
 */
static void WDT_Stop(void)
{
    /* Disable watchdog timer */
    WDTA0WDTE = 0xAC;  /* Write magic value to disable */
}

/**
 * @brief  Write to protected register
 * @note   Performs the protection sequence for writing to protected registers
 * @param  preg: Pointer to protection command register
 * @param  pstatus: Pointer to protection status register
 * @param  value: Value to write
 * @retval None
 */
static void Protected_Write(volatile uint32_t *preg, volatile uint32_t *pstatus, uint32_t value)
{
    volatile uint32_t dummy;

    /* Protection sequence */
    *preg = 0xA5;           /* Write protection command */
    *preg = value;          /* Write target value */
    *preg = ~value;         /* Write inverted value */
    *preg = value;          /* Write target value again */

    /* Wait for protection to complete */
    dummy = *pstatus;
    (void)dummy;            /* Suppress unused variable warning */
}

/*******************************************************************************
 * End of File
 ******************************************************************************/
