/*******************************************************************************
 * @file    main.c
 * @brief   RH850F1KMS-1 Sample Application
 * @target  RH850F1KMS-1
 * @author  Auto-generated
 * @date    2025-11-30
 ******************************************************************************/

/*******************************************************************************
 * Includes
 ******************************************************************************/
#include "iodefine.h"
#include "system_rh850f1kms1.h"

/*******************************************************************************
 * Definitions
 ******************************************************************************/

/* Dummy variables to ensure sections are created for linker */
const char copyright[] = "Copyright 2025"; /* Creates .const section */
volatile int g_dummy_bss;                  /* Creates .bss section */

/* LED Configuration (P8.1) */
#define LED_PIN     (0x0002)    /* P8.1 */

/*******************************************************************************
 * Private Function Prototypes
 ******************************************************************************/
static void LED_Init(void);
static void Delay(uint32_t count);

/*******************************************************************************
 * Main Function
 ******************************************************************************/

/**
 * @brief  Main function
 * @note   Entry point of the application
 * @param  None
 * @retval None (never returns)
 */
int main(void)
{
    /* Initialize LED */
    LED_Init();

    /* Main loop */
    while (1)
    {
        /* Keep LED High */
        PORT.P8 |= LED_PIN;

        /* Delay (0.5 second at 120MHz) */
        Delay(60000000);
    }

    /* Never reached */
    // return 0;
}

/*******************************************************************************
 * Private Functions
 ******************************************************************************/

/**
 * @brief  Initialize LED pin
 * @note   Configures P8.1 as output for LED
 * @param  None
 * @retval None
 */
static void LED_Init(void)
{
    /* Configure P8.1 as GPIO output */
    PORT.PMC8 &= ~LED_PIN;   /* Set as GPIO mode */
    PORT.PM8 &= ~LED_PIN;    /* Set as output mode */
    /* PIPC8 is not available for Port 8 on this device */
    PORT.P8 |= LED_PIN;      /* Set initial state to HIGH */
}

/**
 * @brief  Simple delay function
 * @note   Busy-wait delay (not accurate, for demo only)
 * @param  count: Delay count
 * @retval None
 */
static void Delay(uint32_t count)
{
    volatile uint32_t i;
    for (i = 0; i < count; i++)
    {
        /* Busy wait */
        __nop();
    }
}

/*******************************************************************************
 * End of File
 ******************************************************************************/
