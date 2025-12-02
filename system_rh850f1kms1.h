/*******************************************************************************
 * @file    system_rh850f1kms1.h
 * @brief   RH850F1KMS-1 System Initialization Header
 * @target  RH850F1KMS-1
 * @author  Auto-generated
 * @date    2025-11-30
 ******************************************************************************/

#ifndef SYSTEM_RH850F1KMS1_H
#define SYSTEM_RH850F1KMS1_H

#ifdef __cplusplus
extern "C" {
#endif

/*******************************************************************************
 * Includes
 ******************************************************************************/
#include <stdint.h>

/*******************************************************************************
 * Definitions
 ******************************************************************************/

/* System Clock Frequencies */
#define MAIN_OSC_FREQ       (20000000UL)    /* Main Oscillator: 20MHz */
#define PLL_FREQ            (120000000UL)   /* PLL Output: 120MHz (Target) */
#define CPU_FREQ            (120000000UL)   /* CPU Clock: 120MHz */

/* Clock Control Register Addresses */
#define MOSCE               (*(volatile uint32_t *)0xFFF81100)  /* Main OSC Enable */
#define MOSCS               (*(volatile uint32_t *)0xFFF81104)  /* Main OSC Status */
#define MOSCST              (*(volatile uint32_t *)0xFFF81108)  /* Main OSC Stabilization Time */
#define PLLE                (*(volatile uint32_t *)0xFFF81200)  /* PLL Enable */
#define PLLS                (*(volatile uint32_t *)0xFFF81204)  /* PLL Status */
#define PLLC                (*(volatile uint32_t *)0xFFF81208)  /* PLL Control */
#define CKSC_CPUCLKS_CTL    (*(volatile uint32_t *)0xFFF8A000)  /* CPU Clock Source Select */
#define CKSC_CPUCLKS_ACT    (*(volatile uint32_t *)0xFFF8A008)  /* CPU Clock Source Active */

/* Watchdog Timer Register Addresses */
#define WDTA0WDTE           (*(volatile uint8_t *)0xFFED0000)   /* WDT Enable */

/* Protection Register Addresses */
#define PROTCMD0            (*(volatile uint32_t *)0xFFF80000)  /* Protection Command 0 */
#define PROTS0              (*(volatile uint32_t *)0xFFF80004)  /* Protection Status 0 */
#define PROTCMD1            (*(volatile uint32_t *)0xFFF88000)  /* Protection Command 1 */
#define PROTS1              (*(volatile uint32_t *)0xFFF88004)  /* Protection Status 1 */

/* PLL Configuration */
#define PLL_MR              (0x00)          /* PLL Multiplier: x15 (16MHz * 15 / 2 = 120MHz) */
#define PLL_NR              (0x01)          /* PLL Divider: /2 */

/* Clock Stabilization Time */
#define MOSC_STAB_TIME      (0x0FFF)        /* Main OSC stabilization time */
#define PLL_STAB_TIME       (0x0FFF)        /* PLL stabilization time */

/*******************************************************************************
 * Global Variables
 ******************************************************************************/

/**
 * @brief System Core Clock Frequency (Hz)
 * @note  This variable is updated by SystemCoreClockUpdate()
 */
extern uint32_t SystemCoreClock;

/*******************************************************************************
 * Function Prototypes
 ******************************************************************************/

/**
 * @brief  Initialize the system
 * @note   This function should be called at startup before main()
 * @param  None
 * @retval None
 */
void SystemInit(void);

/**
 * @brief  Update SystemCoreClock variable
 * @note   Updates the SystemCoreClock with current core clock frequency
 * @param  None
 * @retval None
 */
void SystemCoreClockUpdate(void);

/**
 * @brief  Hardware initialization hook
 * @note   Called from startup code before main()
 * @param  None
 * @retval None
 */
void hdwinit(void);

#ifdef __cplusplus
}
#endif

#endif /* SYSTEM_RH850F1KMS1_H */
