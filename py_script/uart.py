import serial
import serial.tools.list_ports
import time
import sys

class UARTLoopbackTester:
    def __init__(self, port=None, baudrate=115200, timeout=2):
        """
        Initialize UART connection for bidirectional communication
        
        Args:
            port: COM port (auto-detect if None)
            baudrate: Communication speed
            timeout: Read timeout in seconds
        """
        self.baudrate = baudrate
        self.timeout = timeout
        self.tests_passed = 0
        self.tests_failed = 0
        
        if port is None:
            port = self.auto_detect_port()
        
        try:
            self.ser = serial.Serial(
                port=port,
                baudrate=baudrate,
                bytesize=serial.EIGHTBITS,
                parity=serial.PARITY_NONE,
                stopbits=serial.STOPBITS_ONE,
                timeout=timeout
            )
            print(f"✓ Connected to {port} at {baudrate} baud")
            print(f"✓ Timeout set to {timeout} seconds\n")
            time.sleep(2)  # Wait for connection to stabilize
            
            # Clear any existing data in buffers
            self.ser.reset_input_buffer()
            self.ser.reset_output_buffer()
            
        except serial.SerialException as e:
            print(f"✗ Error opening port: {e}")
            sys.exit(1)
    
    def auto_detect_port(self):
        """Auto-detect FTDI device"""
        ports = serial.tools.list_ports.comports()
        
        print("Searching for FTDI device...")
        for port in ports:
            if 'FTDI' in port.description or 'USB' in port.description:
                print(f"✓ Found FTDI device: {port.device} - {port.description}")
                return port.device
        
        # If no FTDI found, list all available ports
        print("\nNo FTDI device found. Available ports:")
        for i, port in enumerate(ports, 1):
            print(f"  {i}. {port.device} - {port.description}")
        
        if ports:
            choice = input(f"\nSelect port (1-{len(ports)}): ")
            try:
                idx = int(choice) - 1
                if 0 <= idx < len(ports):
                    return ports[idx].device
            except ValueError:
                pass
        
        print("✗ No valid port selected")
        sys.exit(1)
    
    def send_and_verify(self, data_to_send, description=""):
        """
        Send data and verify the response matches
        
        Args:
            data_to_send: Byte or list of bytes to send
            description: Test description
        
        Returns:
            True if data matches, False otherwise
        """
        # Convert to bytes if needed
        if isinstance(data_to_send, int):
            send_bytes = bytes([data_to_send])
        elif isinstance(data_to_send, list):
            send_bytes = bytes(data_to_send)
        elif isinstance(data_to_send, str):
            send_bytes = data_to_send.encode('ascii')
        else:
            send_bytes = data_to_send
        
        # Clear buffers before test
        self.ser.reset_input_buffer()
        self.ser.reset_output_buffer()
        
        # Send data
        print(f"\n{'='*60}")
        if description:
            print(f"Test: {description}")
        print(f"{'='*60}")
        print(f"→ Sending: {' '.join(f'0x{b:02X}' for b in send_bytes)}")
        
        self.ser.write(send_bytes)
        time.sleep(0.1)  # Small delay for FPGA processing
        
        # Wait for response
        print(f"← Waiting for response...")
        received_bytes = self.ser.read(len(send_bytes))
        
        if not received_bytes:
            print(f"✗ FAILED: No response received (timeout)")
            self.tests_failed += 1
            return False
        
        print(f"← Received: {' '.join(f'0x{b:02X}' for b in received_bytes)}")
        
        # Verify match
        if received_bytes == send_bytes:
            print(f"✓ PASSED: Data matches!")
            self.tests_passed += 1
            return True
        else:
            print(f"✗ FAILED: Data mismatch!")
            print(f"   Expected: {' '.join(f'0x{b:02X}' for b in send_bytes)}")
            print(f"   Received: {' '.join(f'0x{b:02X}' for b in received_bytes)}")
            self.tests_failed += 1
            return False
    
    def interactive_test(self):
        """Interactive mode - user inputs data"""
        print("\n" + "="*60)
        print("INTERACTIVE MODE")
        print("="*60)
        print("Enter data to send (or 'quit' to exit)")
        print("Formats supported:")
        print("  - Single byte (0-255): '42' or '0xAA'")
        print("  - Multiple bytes: '0x01 0x02 0x03'")
        print("  - ASCII string: 'HELLO'")
        print("="*60)
        
        while True:
            try:
                user_input = input("\nEnter data to send: ").strip()
                
                if user_input.lower() in ['quit', 'exit', 'q']:
                    break
                
                # Parse input
                data_to_send = None
                
                # Try parsing as hex bytes (space-separated)
                if ' ' in user_input or user_input.startswith('0x'):
                    try:
                        hex_values = user_input.replace('0x', '').split()
                        data_to_send = [int(h, 16) for h in hex_values]
                    except ValueError:
                        pass
                
                # Try parsing as single number
                if data_to_send is None:
                    try:
                        if user_input.startswith('0x'):
                            value = int(user_input, 16)
                        else:
                            value = int(user_input)
                        
                        if 0 <= value <= 255:
                            data_to_send = value
                        else:
                            print("✗ Value must be 0-255")
                            continue
                    except ValueError:
                        # Treat as ASCII string
                        data_to_send = user_input
                
                # Send and verify
                self.send_and_verify(data_to_send, "User Input Test")
                
            except KeyboardInterrupt:
                print("\n\nTest interrupted by user")
                break
            except Exception as e:
                print(f"✗ Error: {e}")
    
    def automated_tests(self):
        """Run automated test suite"""
        print("\n" + "="*60)
        print("AUTOMATED TEST SUITE")
        print("="*60)
        
        # Test 1: Single bytes
        print("\n[Test Set 1: Common Byte Patterns]")
        test_bytes = [0x00, 0x55, 0xAA, 0xFF, 0x01, 0x7F, 0x80]
        for byte_val in test_bytes:
            self.send_and_verify(byte_val, f"Single Byte 0x{byte_val:02X}")
            time.sleep(0.3)
        
        # Test 2: Multiple bytes
        print("\n[Test Set 2: Multi-Byte Sequences]")
        multi_byte_tests = [
            ([0x01, 0x02, 0x03], "Sequential bytes"),
            ([0xDE, 0xAD, 0xBE, 0xEF], "Pattern DEADBEEF"),
            ([0xFF, 0x00, 0xFF, 0x00], "Alternating pattern"),
        ]
        for data, desc in multi_byte_tests:
            self.send_and_verify(data, desc)
            time.sleep(0.3)
        
        # Test 3: ASCII strings
        print("\n[Test Set 3: ASCII Strings]")
        string_tests = ["HELLO", "FPGA", "TEST", "12345"]
        for text in string_tests:
            self.send_and_verify(text, f"String '{text}'")
            time.sleep(0.3)
        
        # Test 4: Edge cases
        print("\n[Test Set 4: Edge Cases]")
        self.send_and_verify([0x00] * 10, "All zeros (10 bytes)")
        time.sleep(0.3)
        self.send_and_verify([0xFF] * 10, "All ones (10 bytes)")
        time.sleep(0.3)
    
    def print_summary(self):
        """Print test summary"""
        total = self.tests_passed + self.tests_failed
        if total == 0:
            return
        
        print("\n" + "="*60)
        print("TEST SUMMARY")
        print("="*60)
        print(f"Total Tests: {total}")
        print(f"✓ Passed: {self.tests_passed}")
        print(f"✗ Failed: {self.tests_failed}")
        
        if self.tests_failed == 0:
            print("\n🎉 ALL TESTS PASSED! 🎉")
        else:
            success_rate = (self.tests_passed / total) * 100
            print(f"\nSuccess Rate: {success_rate:.1f}%")
        print("="*60)
    
    def close(self):
        """Close serial connection"""
        if self.ser.is_open:
            self.ser.close()
            print("\n✓ Serial port closed")


def main():
    """Main program"""
    print("="*60)
    print("FPGA UART BIDIRECTIONAL LOOPBACK TESTER")
    print("="*60)
    print("\nThis program will:")
    print("1. Send data from Python → FTDI → FPGA RX")
    print("2. FPGA echoes data back → FPGA TX → FTDI → Python")
    print("3. Verify received data matches sent data")
    print("="*60)
    
    # Initialize tester
    tester = UARTLoopbackTester(baudrate=115200, timeout=2)
    
    try:
        # Main menu
        while True:
            print("\n" + "="*60)
            print("SELECT TEST MODE")
            print("="*60)
            print("1. Automated Test Suite (recommended)")
            print("2. Interactive Mode (manual input)")
            print("3. Single Quick Test")
            print("4. Quit")
            print("="*60)
            
            choice = input("Enter choice (1-4): ").strip()
            
            if choice == '1':
                tester.automated_tests()
                tester.print_summary()
                
            elif choice == '2':
                tester.interactive_test()
                tester.print_summary()
                
            elif choice == '3':
                print("\nQuick test with byte 0x55...")
                tester.send_and_verify(0x55, "Quick Test")
                
            elif choice == '4':
                break
                
            else:
                print("✗ Invalid choice, please try again")
    
    except KeyboardInterrupt:
        print("\n\nProgram interrupted by user")
    except Exception as e:
        print(f"\n✗ Error: {e}")
    finally:
        tester.print_summary()
        tester.close()


if __name__ == "__main__":
    main()
    