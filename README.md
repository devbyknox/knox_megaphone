# Knox Megaphone

A comprehensive megaphone system for FiveM servers with support for handheld megaphones and vehicle-mounted megaphones. Features realistic audio effects, 3D props, and integration with pma-voice.

## Features

- **Handheld Megaphone**: Use megaphone as an inventory item or command
- **Vehicle Megaphone**: Built-in megaphone for specific vehicles with keybind support
- **Realistic Audio Effects**: Custom audio submix with frequency filtering for authentic megaphone sound
- **3D Prop**: Visual megaphone prop attached to player's hand
- **Extended Range**: Voice range increased to 30.0 units when using megaphone
- **Volume Control**: Dynamic volume adjustment based on player's talking state
- **State Synchronization**: Server-side state management for multiplayer support

## Requirements

- **ESX Framework**: Latest version of es_extended
- **ox_lib**: Required for UI components and notifications
- **ox_inventory**: Required for item-based megaphone usage
- **pma-voice**: Required for voice system and audio submix integration

## Installation

1. Download and place the resource in your `resources/[creators]/[leo]/` directory
2. Add the megaphone item to your ox_inventory:
   - Copy the contents of `install/ox_inventory_item.lua`
   - Add it to your `ox_inventory/data/items.lua` file
   - Or add it to your custom items file
3. Add the megaphone image to your inventory:
   - Copy `install/images/megaphone.png` to your inventory images directory
4. Configure the resource in `config/config.lua`
5. Add the resource to your `server.cfg`:
   ```
   ensure knox_megaphone
   ```
6. Restart your server

## Configuration

### Basic Settings (`config/config.lua`)

```lua
Config.UseItem = true              -- Enable/disable item-based megaphone
Config.MegaphoneItem = 'megaphone' -- Item name in ox_inventory
Config.UseCommand = false          -- Enable/disable command-based megaphone
Config.CommandName = 'megaphone'   -- Command name (if UseCommand is true)
```

### Vehicle Megaphone Settings

```lua
Config.CarKeyBind = 'M'            -- Keybind for vehicle megaphone
Config.CarKeyBindDescription = 'Turn On/Off Megaphone in vehicle'

Config.AllowedCars = {            -- Vehicles that can use built-in megaphone
    'polbuffalostx',
    -- Add more vehicle models here
}
```

## Usage

### Handheld Megaphone

#### Using Item (Recommended)

1. Ensure you have the `megaphone` item in your inventory
2. Use the item from your inventory
3. The megaphone prop will appear in your hand
4. Your voice range will be extended to 30.0 units
5. Use the item again to deactivate

#### Using Command

If `Config.UseCommand` is enabled:

```
/megaphone
```

### Vehicle Megaphone

1. Enter a vehicle listed in `Config.AllowedCars`
2. Press the configured keybind (default: `M`)
3. Your voice will be transmitted through the vehicle's megaphone system
4. Press the keybind again to deactivate

**Note**: Vehicle megaphone automatically deactivates when you exit the vehicle.

## Features Explained

### Audio Submix System

The resource creates custom audio submixes that:
- Apply frequency filtering (300Hz - 6000Hz) for authentic megaphone sound
- Use radio FX effects for realistic audio processing
- Adjust volume dynamically based on player state

### Voice Range Extension

When megaphone is active:
- Normal voice range is overridden to 30.0 units
- All players within range can hear the megaphone transmission
- Volume is automatically adjusted for optimal clarity

### State Synchronization

The resource uses FiveM's state bag system to:
- Synchronize megaphone status across all clients
- Ensure proper audio effects for all players
- Maintain consistent multiplayer experience

### Volume Control

Dynamic volume adjustment:
- **Talking**: Volume set to 3.0x for active speech
- **Idle**: Volume set to 2.5x for background audio
- **Inactive**: Volume reset to normal

## File Structure

```
knox_megaphone/
├── client/
│   ├── client.lua          # Handheld megaphone logic
│   └── cl_car.lua          # Vehicle megaphone logic
├── config/
│   └── config.lua          # Configuration file
├── install/
│   ├── ox_inventory_item.lua  # ox_inventory item definition
│   └── images/
│       └── megaphone.png     # Item icon
├── fxmanifest.lua          # Resource manifest
└── README.md               # This file
```

## Technical Details

### Audio Submix Configuration

- **Effect Type**: Radio FX
- **Frequency Low**: 300.0 Hz
- **Frequency High**: 6000.0 Hz
- **Output Channels**: Configured for optimal megaphone sound

### Animation

- **Dictionary**: `molly@megaphone`
- **Animation**: `megaphone_clip`
- **Loop**: Continuous while active

### Prop Details

- **Model**: `prop_megaphone_01`
- **Bone**: Hand bone (28422)
- **Position**: Precisely attached to player's hand

## Troubleshooting

### Megaphone Not Working

1. Ensure all dependencies are installed and running
2. Check that pma-voice is properly configured
3. Verify the item exists in ox_inventory
4. Check server console for any errors

### Vehicle Megaphone Not Activating

1. Verify the vehicle model is in `Config.AllowedCars`
2. Ensure you're using the correct keybind
3. Check that you're inside the vehicle (not just near it)

### Audio Issues

1. Verify pma-voice is running and configured correctly
2. Check audio submix registration in server console
3. Ensure players have proper audio settings

## Support

For issues, suggestions, or contributions, please contact the resource author or create an issue in the repository.

## License

This resource is provided as-is. Modify and use according to your server's needs.

## Credits

- **Author**: knox
- **Framework**: ESX
- **Voice System**: pma-voice
- **Inventory**: ox_inventory
- **UI Library**: ox_lib