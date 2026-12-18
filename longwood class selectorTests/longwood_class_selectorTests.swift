//
//  longwood_class_selectorTests.swift
//  longwood class selectorTests
//
//  Created by Cade Kukk on 4/5/25.
//

import Testing
@testable import longwood_class_selector

/// A course with only the fields the conflict rules read filled in.
private func makeCourse(
    _ code: String,
    days: [Weekday],
    time: String,
    labDays: [Weekday]? = nil,
    labTime: String? = nil
) -> Course {
    Course(
        courseCode: code,
        title: code,
        instructor: "Test Instructor",
        location: "Test Hall 100",
        meetingTime: time,
        meetingDays: days,
        credits: 3,
        description: "",
        prerequisites: [],
        department: "Test",
        semester: "Fall 2025",
        capacity: 30,
        currentEnrollment: 0,
        isWaitlistAvailable: true,
        hasLab: labDays != nil,
        labMeetingTime: labTime,
        labMeetingDays: labDays
    )
}

@MainActor
struct ScheduleConflictTests {

    @Test func overlappingLecturesConflict() {
        let viewModel = RegistrationViewModel()
        let registered = makeCourse("ACCT 240", days: [.monday, .wednesday, .friday], time: "9:00 AM - 9:50 AM")
        let candidate = makeCourse("POLS 101", days: [.monday, .wednesday, .friday], time: "9:00 AM - 9:50 AM")
        viewModel.registeredCourses = [registered]

        #expect(viewModel.hasScheduleConflict(candidate)?.id == registered.id)
    }

    @Test func backToBackLecturesDoNotConflict() {
        let viewModel = RegistrationViewModel()
        let registered = makeCourse("ACCT 240", days: [.monday, .wednesday, .friday], time: "9:00 AM - 9:50 AM")
        let candidate = makeCourse("HIST 100", days: [.monday, .wednesday, .friday], time: "9:50 AM - 10:40 AM")
        viewModel.registeredCourses = [registered]

        #expect(viewModel.hasScheduleConflict(candidate) == nil)
    }

    @Test func newCourseLabAgainstRegisteredLecture() {
        let viewModel = RegistrationViewModel()
        let registered = makeCourse("MATH 261", days: [.tuesday, .thursday], time: "2:00 PM - 3:15 PM")
        let candidate = makeCourse(
            "BIOL 121", days: [.monday, .wednesday, .friday], time: "9:00 AM - 9:50 AM",
            labDays: [.tuesday], labTime: "2:00 PM - 3:50 PM"
        )
        viewModel.registeredCourses = [registered]

        #expect(viewModel.hasScheduleConflict(candidate)?.id == registered.id)
    }

    @Test func registeredCourseLabAgainstNewLecture() {
        let viewModel = RegistrationViewModel()
        let registered = makeCourse(
            "BIOL 121", days: [.monday, .wednesday, .friday], time: "9:00 AM - 9:50 AM",
            labDays: [.tuesday], labTime: "2:00 PM - 3:50 PM"
        )
        let candidate = makeCourse("MATH 261", days: [.tuesday, .thursday], time: "2:00 PM - 3:15 PM")
        viewModel.registeredCourses = [registered]

        #expect(viewModel.hasScheduleConflict(candidate)?.id == registered.id)
        // The Schedule tab's check already caught this pair; registration now agrees with it.
        #expect(viewModel.checkForScheduleConflicts(coursesToCheck: [registered, candidate]).count == 1)
    }

    @Test func registerRefusesCourseOverlappingARegisteredLab() {
        let viewModel = RegistrationViewModel()
        let registered = makeCourse(
            "BIOL 121", days: [.monday, .wednesday, .friday], time: "9:00 AM - 9:50 AM",
            labDays: [.tuesday], labTime: "2:00 PM - 3:50 PM"
        )
        let candidate = makeCourse("MATH 261", days: [.tuesday, .thursday], time: "2:00 PM - 3:15 PM")
        viewModel.registeredCourses = [registered]

        viewModel.registerForCourse(candidate)

        #expect(viewModel.registeredCourses.map(\.id) == [registered.id])
    }

    @Test func replaceSwapsTheOnlyConflictingCourse() {
        let viewModel = RegistrationViewModel()
        let registered = makeCourse("ACCT 240", days: [.monday, .wednesday, .friday], time: "9:00 AM - 9:50 AM")
        let candidate = makeCourse("POLS 101", days: [.monday, .wednesday, .friday], time: "9:00 AM - 9:50 AM")
        viewModel.registeredCourses = [registered]

        #expect(viewModel.replaceAndRegister(dropCourse: registered, registerCourse: candidate))

        #expect(viewModel.registeredCourses.map(\.id) == [candidate.id])
    }

    @Test func replaceChangesNothingWhenAnotherConflictRemains() {
        let viewModel = RegistrationViewModel()
        let first = makeCourse("ACCT 240", days: [.monday, .wednesday, .friday], time: "9:00 AM - 9:50 AM")
        let second = makeCourse("ACCT 242", days: [.tuesday, .thursday], time: "11:00 AM - 12:15 PM")
        // Lecture overlaps ACCT 240, lab overlaps ACCT 242.
        let candidate = makeCourse(
            "CHEM 101", days: [.monday, .wednesday, .friday], time: "9:00 AM - 9:50 AM",
            labDays: [.tuesday], labTime: "11:00 AM - 12:50 PM"
        )
        viewModel.registeredCourses = [first, second]

        #expect(!viewModel.replaceAndRegister(dropCourse: first, registerCourse: candidate))

        #expect(viewModel.registeredCourses.map(\.id) == [first.id, second.id])
    }
}
