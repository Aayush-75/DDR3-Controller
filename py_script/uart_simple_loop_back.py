import serial
import serial.tools.list_ports
import time

def find_serial_port():
    """Auto-detect serial port"""
    ports = serial.tools.list_ports.comports()
    
    print("Available serial ports:")
    for i, port in enumerate(ports):
        print(f"{i+1}. {port.device} - {port.description}")
    
    if not ports:
        print("No serial ports found!")
        return None
    
    # Try to find FTDI
    for port in ports:
        if 'FTDI' in port.description or 'USB' in port.description:
            print(f"\nAuto-selected: {port.device}")
            return port.device
    
    # Otherwise use first port
    print(f"\nUsing first port: {ports[0].device}")
    return ports[0].device

def test_uart_loopback():
    """Test UART loopback communication"""
    
    print("="*60)
    print("UART Loopback Test - Simple Version")
    print("="*60)
    
    # Find serial port
    port = find_serial_port()
    if not port:
        return
    
    # Open serial connection
    try:
        ser = serial.Serial(
            port=port,
            baudrate=115200,
            bytesize=8,
            parity='N',
            stopbits=1,
            timeout=2
        )
        print(f"\nConnected to {port} at 115200 baud")
        time.sleep(2)  # Wait for connection to stabilize
        
        # Clear buffers
        ser.reset_input_buffer()
        ser.reset_output_buffer()
        
    except Exception as e:
        print(f"Error opening port: {e}")
        return
    
    # Test loop
    test_passed = 0
    test_failed = 0
    
    try:
        while True:
            print("\n" + "="*60)
            print("Menu:")
            print("1. Test single byte")
            print("2. Test multiple bytes")
            print("3. Auto test (common values)")
            print("4. Exit")
            print("="*60)
            
            choice = input("Enter choice (1-4): ").strip()
            
            if choice == '1':
                # Single byte test
                user_input = input("\nEnter a number (0-255): ").strip()
                try:
                    value = int(user_input)
                    if 0 <= value <= 255:
                        print(f"\nSending: {value} (0x{value:02X})")
                        
                        # Clear buffer
                        ser.reset_input_buffer()
                        
                        # Send byte
                        ser.write(bytes([value]))
                        
                        # Wait for response
                        time.sleep(0.1)
                        response = ser.read(1)
                        
                        if response:
                            received = response[0]
                            print(f"Received: {received} (0x{received:02X})")
                            
                            if received == value:
                                print("✓ SUCCESS: Data matches!")
                                test_passed += 1
                            else:
                                print(f"✗ FAIL: Mismatch (sent {value}, got {received})")
                                test_failed += 1
                        else:
                            print("✗ FAIL: No response from FPGA")
                            test_failed += 1
                    else:
                        print("Error: Value must be 0-255")
                except ValueError:
                    print("Error: Please enter a valid number")
            
            elif choice == '2':
                # Multiple bytes test
                user_input = input("\nEnter numbers separated by spaces (e.g. 10 20 30): ").strip()
                try:
                    values = [int(x) for x in user_input.split()]
                    if all(0 <= v <= 255 for v in values):
                        print(f"\nSending {len(values)} bytes: {values}")
                        
                        # Clear buffer
                        ser.reset_input_buffer()
                        
                        # Send all bytes
                        ser.write(bytes(values))
                        
                        # Wait for all responses
                        time.sleep(0.2 * len(values))
                        received = ser.read(len(values))
                        
                        if len(received) == len(values):
                            received_list = list(received)
                            print(f"Received {len(received)} bytes: {received_list}")
                            
                            if received_list == values:
                                print("✓ SUCCESS: All data matches!")
                                test_passed += 1
                            else:
                                print(f"✗ FAIL: Mismatch")
                                print(f"  Sent:     {values}")
                                print(f"  Received: {received_list}")
                                test_failed += 1
                        else:
                            print(f"✗ FAIL: Expected {len(values)} bytes, got {len(received)}")
                            test_failed += 1
                    else:
                        print("Error: All values must be 0-255")
                except ValueError:
                    print("Error: Please enter valid numbers")
            
            elif choice == '3':
                # Auto test
                print("\nRunning auto test with common values...")
                test_values = [0x00, 0x55, 0xAA, 0xFF, 0x01, 0x7F, 0x80, 42, 100, 200]
                
                for val in test_values:
                    print(f"\nTest value: {val} (0x{val:02X})")
                    
                    # Clear buffer
                    ser.reset_input_buffer()
                    
                    # Send
                    ser.write(bytes([val]))
                    
                    # Receive
                    time.sleep(0.1)
                    response = ser.read(1)
                    
                    if response and response[0] == val:
                        print(f"  ✓ PASS")
                        test_passed += 1
                    else:
                        if response:
                            print(f"  ✗ FAIL (got {response[0]})")
                        else:
                            print(f"  ✗ FAIL (no response)")
                        test_failed += 1
                    
                    time.sleep(0.2)
            
            elif choice == '4':
                print("\nExiting...")
                break
            
            else:
                print("Invalid choice")
            
            # Show statistics
            if test_passed + test_failed > 0:
                print("\n" + "-"*60)
                print(f"Statistics: Passed={test_passed}, Failed={test_failed}")
                success_rate = (test_passed / (test_passed + test_failed)) * 100
                print(f"Success Rate: {success_rate:.1f}%")
                print("-"*60)
    
    except KeyboardInterrupt:
        print("\n\nTest interrupted by user")
    
    finally:
        ser.close()
        print("\nSerial port closed")
        print("\n" + "="*60)
        print("Final Results:")
        print(f"  Tests Passed: {test_passed}")
        print(f"  Tests Failed: {test_failed}")
        if test_passed + test_failed > 0:
            success_rate = (test_passed / (test_passed + test_failed)) * 100
            print(f"  Success Rate: {success_rate:.1f}%")
        print("="*60)

if __name__ == "__main__":
    test_uart_loopback()