//
//  GlobalData.swift
//  FieldBlaze
//
//  Created by Sakshi on 20/04/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import Foundation
import UIKit

class GlobalData: NSObject {
    static var allDoctor = [Doctor]()
    static var allUsers = [UserModel]()
    static var CustomerDetail = [Doctor]()
    static var allPassbook = [Passbook]()
    static var allPassbookProduct = [ProductByPriceBook]()
    static var allParentAccount = [ParentAccount]()
    static var allHeadQuaters = [HeadQuarters]()
    static var allZone = [Zone]()
    static var allVisits = [Visits]()
    static var allTourPlan = [TourPlan]()
    static var allTodaysVisits = [TodaysVisit]()
    static var allContacts = [Contacts]()
    static var allOrders = [Order]()
    static var allStock = [Stock]()
    static var allStockLineItems = [StockLineItems]()
    static var allReturns = [Returns]()
    static var allReturnsLineItems = [ReturnsLineItems]()
    static var allBeatPlan = [BeatPlan]()
    static var allScheme = [Scheme]()
    static var allTasks = [Tasks]()
    static var allDistributor = [Distributor]()
    static var allapproval = [Approval]()
    static var allExpense = [Expense]()
    static var allExpenseLineItem = [ExpenseLineItem]()
    static var allNotes = [Notes]()
    static var allProducts = [Products]()
    static var allBannerImages = [BannerImage]()
    static var allAttendance = [Attendance]()
    static var allHolidays = [Holiday]()
    static var user = User(dict: [:])
}
