//
//  Contract+Types.swift
//  tws-api-swift
//
//  Created by Sten Soosaar on 06.06.2026.
//


public extension IBPBContract {
	
	/// The security's type
	/// conveniance setter/getter for `secType`
	var type: SecuritiesType? {
		get {
			SecuritiesType(rawValue: secType)
		}
		set {
			if let value = newValue {
				secType = value.rawValue
			} else {
				clearSecType()
			}
		}
	}
	
	/// Security's identifier when querying contract's details or placing orders
	/// conveniance setter/getter for `secIDType+secID`
	var idType: IDType? {
		get {
			IDType(rawValue: secIDType)
		}
		set {
			if let value = newValue {
				secIDType = value.rawValue
			} else {
				clearSecIDType()
			}
		}
	}
	
	/// Option contract exercise right
	/// conveniance setter/getter for `right`
	var executionRight: ExecutionRight? {
		get {
			ExecutionRight(rawValue: right)
		}
		set {
			if let value = newValue {
				right = value.rawValue
			} else {
				clearRight()
			}
		}
	}
	
}
