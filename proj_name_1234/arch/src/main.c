/**
 * @file main.c
 * @date 20250526
 * @author flynnty
 * @copyright flynnty 2025
 *
 * @brief
 * Project Main
 *
 */

/**** Includes ********************************************************************************************************/
#include "app_version.h"
#include "error.h"
#include <stdint.h>
#include <zephyr/kernel.h>
#include <zephyr/logging/log.h>
#include <zephyr/task_wdt/task_wdt.h>
#include <zephyr/zbus/zbus.h>

/**** Defines *********************************************************************************************************/

#define WATCHDOG_NODE DEVICE_DT_GET_OR_NULL( DT_ALIAS( watchdog0 ) )

/**** Types ***********************************************************************************************************/
/**** Variables *******************************************************************************************************/
/**** Macros **********************************************************************************************************/

LOG_MODULE_REGISTER( app, CONFIG_APP_LOG_LEVEL );

/**** Prototypes ******************************************************************************************************/
/**** Definitions *****************************************************************************************************/

int main( void )
{
    int ret = ERR_OK;
    LOG_DBG( "App version: %s-%s", APP_VERSION_STRING, STRINGIFY( APP_BUILD_VERSION ) );

    // Initialize task watchdog - this connects software channels to hardware IWDG
    ret = task_wdt_init( WATCHDOG_NODE );
    if( ret != (int)ERR_OK ) {
        LOG_ERR( "Task watchdog init failed: %d", ret );
        return ret;
    }

    return ret;
}