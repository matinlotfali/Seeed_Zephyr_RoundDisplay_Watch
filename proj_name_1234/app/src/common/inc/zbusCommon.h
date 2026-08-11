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
#include <zephyr/posix/time.h>
#include <zephyr/zbus/zbus.h>

/**** Defines *********************************************************************************************************/
/**** Types ***********************************************************************************************************/
/**** Variables *******************************************************************************************************/
/**** Macros **********************************************************************************************************/
/**** Prototypes ******************************************************************************************************/
/**** Definitions *****************************************************************************************************/

/****************************** Template Message Definitions *****************************/

#if CONFIG_APP_TEMPLATE_DRIVER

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

/****************************** ZBUS Common *****************************/

// identifies the message type in the queue
typedef enum
{
// Template Message Type
#if CONFIG_APP_TEMPLATE_DRIVER
    ZBUS_TYPE_TEMPLATE_VAL_SET,
    ZBUS_TYPE_TEMPLATE_VAL_PUB_REQ,
#endif
    ZBUS_TYPE_COUNT
} ZbusMsgType;

// structure holding the different message types
typedef struct
{
    // Template Message
    ZbusMsgType type;
    union
    {
#if CONFIG_APP_TEMPLATE_DRIVER
        ZbusMsgTemplate template;
#endif
    } msg;
} ZbusMsgContainer;
