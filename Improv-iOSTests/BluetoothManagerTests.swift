//
//  BluetoothManagerTests.swift
//  Improv-iOSTests
//

import XCTest
import CoreBluetooth
import ObjectiveC
@testable import Improv_iOS

final class BluetoothManagerTests: XCTestCase {

    func test_didDisconnectPeripheral_reportsDisconnect() throws {
        let delegate = MockBluetoothManagerDelegate()
        let sut = BluetoothManager()
        sut.delegate = delegate
        let peripheral = try makePeripheral()

        sut.centralManager(try makeCentralManager(), didDisconnectPeripheral: peripheral, error: nil)

        XCTAssertTrue(delegate.didDisconnectCalled)
        XCTAssertFalse(delegate.didConnectCalled)
        XCTAssertIdentical(delegate.lastPeripheral, peripheral)
    }

    func test_didDisconnectPeripheral_clearsConnectedDevice() throws {
        let bluetoothManager = BluetoothManager()
        let improvManager = ImprovManager(bluetoothManager: bluetoothManager)
        let peripheral = try makePeripheral()
        improvManager.didConnect(peripheral: peripheral)
        XCTAssertIdentical(improvManager.connectedDevice, peripheral)

        bluetoothManager.centralManager(
            try makeCentralManager(),
            didDisconnectPeripheral: peripheral,
            error: nil
        )

        XCTAssertNil(improvManager.connectedDevice)
    }

    // MARK: - Helpers

    /// CoreBluetooth has no public way to create a peripheral, so it is allocated through the runtime.
    private func makePeripheral() throws -> CBPeripheral {
        let peripheral: CBPeripheral = try makeUninitialized()
        peripheral.setValue(UUID(), forKey: "identifier")
        return peripheral
    }

    /// Never initialized, so that the tests don't ask for Bluetooth permission.
    private func makeCentralManager() throws -> CBCentralManager {
        try makeUninitialized()
    }

    /// The object is leaked on purpose: CoreBluetooth's `dealloc` expects an initialized object.
    private func makeUninitialized<T: NSObject>() throws -> T {
        let object = try XCTUnwrap(class_createInstance(T.self, 0) as? T)
        _ = Unmanaged.passRetained(object)
        return object
    }
}
