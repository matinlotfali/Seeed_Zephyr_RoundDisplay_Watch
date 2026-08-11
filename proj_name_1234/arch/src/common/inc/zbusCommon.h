/**
 * @file zbus_common.h
 * @date 20250526
 * @author flynnty
 * @copyright flynnty 2025
 *
 * @brief
 * Zbus Module
 *
 */
#pragma once

/**** Includes ********************************************************************************************************/
#include <stdint.h>
#include <zephyr/zbus/zbus.h>

/**** Defines *********************************************************************************************************/
/**** Types ***********************************************************************************************************/
/**** Variables *******************************************************************************************************/
/**** Macros **********************************************************************************************************/
/**** Prototypes ******************************************************************************************************/
/**** Definitions *****************************************************************************************************/

/**** Template Message Definitions ************************************************************************************/

#ifdef CONFIG_APP_TEMPLATE_DRIVER

// Template Type enum order matches template-group.template order
typedef enum
{
    TEMPLATE_TYPE_0 = 0,
    TEMPLATE_TYPE_1,
    TEMPLATE_TYPE_2,
    TEMPLATE_TYPE_3,
} ZbusTypeTemplate;

typedef struct
{
    ZbusTypeTemplate type;
    uint32_t val;
} ZbusMsgTemplate;

ZBUS_CHAN_DECLARE( ZBUS_CHAN_TEMPLATE_VAL_SET, ZBUS_CHAN_TEMPLATE_VAL_SUB, ZBUS_CHAN_TEMPLATE_VAL_PUB_REQ );

#endif // CONFIG_APP_TEMPLATE_DRIVER

/**** Button Message Definitions **************************************************************************************/

#ifdef CONFIG_APP_BUTTON_DRIVER
typedef enum
{
    BTN_EVENT_NONE = 0,
    BTN_EVENT_SHORT,
    BTN_EVENT_MED,
    BTN_EVENT_LONG,
    BTN_EVENT_CNT
} ZbusEventButton;

// Button Type enum order matches buttons-group.buttons order
typedef enum
{
    BTN_TYPE_PWR = 0,
    BTN_TYPE_MENU,
    BTN_TYPE_BLE,
    BTN_TYPE_WIFI,
    BTN_TYPE_CNT
} ZbusTypeButton;

typedef struct
{
    ZbusTypeButton type;
    ZbusEventButton event;
} ZbusMsgButton;

ZBUS_CHAN_DECLARE( ZBUS_CHAN_BUTTON_SUB );

#endif // CONFIG_APP_BUTTON_DRIVER

/**** LED Message Definitions *****************************************************************************************/

#ifdef CONFIG_APP_LED_DRIVER

typedef enum
{
    LED_TYPE_LED0 = 0,
    LED_TYPE_LED1,
    LED_TYPE_LED2,
    LED_TYPE_LED3
} ZbusTypeLed;

typedef enum
{
    LED_MODE_OFF = 0,
    LED_MODE_ON,
    LED_MODE_TOGGLE,
    LED_MODE_FLASH,
    LED_MODE_PULSE
} ZbusModeLed;

typedef struct
{
    ZbusTypeLed idx; // LED number
    ZbusModeLed mode;
    bool state;
    uint32_t dutyHighMs;
    uint32_t dutyLowMs;
} ZbusMsgLed;

ZBUS_CHAN_DECLARE( ZBUS_CHAN_LED_STATE_SET, ZBUS_CHAN_LED_STATE_RESP, ZBUS_CHAN_LED_STATE_REQ );

#endif // CONFIG_APP_LED_DRIVER

/**** ZBUS Common *****************************************************************************************************/

// identifies the message type in the queue
typedef enum
{
// Template Message Type
#ifdef CONFIG_APP_TEMPLATE_DRIVER
    ZBUS_TYPE_TEMPLATE_VAL_SET,
    ZBUS_TYPE_TEMPLATE_VAL_PUB_REQ,
#endif // CONFIG_APP_TEMPLATE_DRIVER

// Button Message Type
#ifdef CONFIG_APP_BUTTON_DRIVER
#endif // CONFIG_APP_BUTTON_DRIVER

// LED Message Type
#ifdef CONFIG_APP_LED_DRIVER
    ZBUS_TYPE_LED_STATE_SET,
    ZBUS_TYPE_LED_STATE_RESP,
    ZBUS_TYPE_LED_STATE_REQ,
#endif // CONFIG_APP_LED_DRIVER

    ZBUS_TYPE_COUNT
} ZbusMsgType;

// structure holding the different message types
typedef struct
{
    // Template Message
    ZbusMsgType type;
    union
    {
#ifdef CONFIG_APP_TEMPLATE_DRIVER
        ZbusMsgTemplate template;
#endif // CONFIG_APP_TEMPLATE_DRIVER

#ifdef CONFIG_APP_BUTTON_DRIVER
        ZbusMsgButton button;
#endif // CONFIG_APP_BUTTON_DRIVER

#ifdef CONFIG_APP_LED_DRIVER
        ZbusMsgLed led;
#endif // CONFIG_APP_LED_DRIVER

    } msg;
} ZbusMsgContainer;