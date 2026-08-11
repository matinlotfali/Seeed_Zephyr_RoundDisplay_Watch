/**
 * @file appBtnLed.c
 * @date 20250924
 * @author flynnty
 * @copyright flynnty 2025
 *
 * @brief
 * Basic app to connect buttons to LEDs
 *
 */

/**** Includes ********************************************************************************************************/
#include "appBtnLed.h"
#include "error.h"
#include "zbusCommon.h"

/**** Defines *********************************************************************************************************/
/**** Types ***********************************************************************************************************/
/**** Variables *******************************************************************************************************/

/**** Prototypes ******************************************************************************************************/
static void zbusListenerCb( const struct zbus_channel *chan );

/**** Macros **********************************************************************************************************/
ZBUS_LISTENER_DEFINE( btn_led_lis, zbusListenerCb );
ZBUS_CHAN_ADD_OBS( ZBUS_CHAN_BUTTON_SUB, btn_led_lis, 0 );

/**** Definitions *****************************************************************************************************/

static void zbusListenerCb( const struct zbus_channel *chan )
{

    if( chan == &ZBUS_CHAN_BUTTON_SUB ) {
        ZbusMsgContainer zbus = { 0 };
        zbus.msg.button = *(ZbusMsgButton *)zbus_chan_const_msg( chan );

        if( zbus.msg.button.event == BTN_EVENT_SHORT ) {
            ZbusMsgLed ledMsg = { .idx = zbus.msg.button.type, .mode = LED_MODE_TOGGLE, .dutyHighMs = 0, .dutyLowMs = 0 };
            zbus_chan_pub( &ZBUS_CHAN_LED_STATE_SET, &ledMsg, K_NO_WAIT );
        }
    }
}