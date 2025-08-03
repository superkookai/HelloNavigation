//
//  ContentView.swift
//  HelloNavigation
//
//  Created by Weerawut Chaiyasomboon on 02/08/2568.
//

import SwiftUI

struct DoctorScreen: View {
    @Environment(Router.self) var router
    
    var body: some View {
        VStack {
            Text("Doctor Screen")
            
            Button("Go to List") {
                router.push(.doctor(.list))
            }
            
            Button("Go to Create") {
                router.push(.doctor(.create))
            }
            
        }
    }
}

struct DoctorListScreen: View {
    @Environment(Router.self) var router
    
    var body: some View {
        List {
            ForEach(0..<4, id: \.self) { i in
                Text("Doctor: \(i + 1)")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        let doctor = Doctor(name: "D\(i+1)")
                        router.push(.doctor(.detail(doctor)))
                    }
            }
        }
        .listStyle(.plain)
    }
}

struct PatientScreen: View {
    var body: some View {
        Text("Patient Screen")
    }
}

struct Doctor: Hashable, Identifiable {
    let id: UUID = UUID()
    let name: String
}

//MARK: - Routing
enum DoctorRoutes: Hashable {
    case list
    case create
    case detail(Doctor)
    
    @ViewBuilder
    var destination: some View {
        switch self {
        case .list:
            DoctorListScreen()
        case .create:
            Text("Create Doctor")
        case .detail(let doctor):
            Text("Detail of Doctor: \(doctor.name)")
        }
    }
}

enum PatientRoutes: Hashable {
    case list
    case create
    
    @ViewBuilder
    var destination: some View {
        switch self {
        case .list:
            Text("List of Patients")
        case .create:
            Text("Create Patient")
        }
    }
}

enum AppTab: Hashable {
    case doctors
    case patients
}

enum Route: Hashable {
    case doctor(DoctorRoutes)
    case patient(PatientRoutes)
    
    @ViewBuilder
    var destination: some View {
        switch self {
        case .doctor(let doctorRoutes):
            doctorRoutes.destination
        case .patient(let patientRoutes):
            patientRoutes.destination
        }
    }
    
    var tab: AppTab {
        switch self {
        case .doctor:
            return .doctors
        case .patient:
            return .patients
        }
    }
}

@Observable
class Router {
    var routes: [AppTab : [Route]] = [:]
    
    func push(_ route: Route) {
        let tab = route.tab
        routes[tab, default: []].append(route)
    }
    
    subscript(tab: AppTab) -> [Route] {
        get { routes[tab] ?? [] }
        set { routes[tab] = newValue }
    }
}

struct ContentView: View {
    @Environment(Router.self) var router
    
    var body: some View {
        @Bindable var router = router
        
        TabView {
            NavigationStack(path: $router[.doctors]) {
                DoctorScreen()
                    .navigationDestination(for: Route.self) { route in
                        route.destination
                    }
            }
            .tabItem {
                Label("Doctors", systemImage: "plus")
            }
            
            NavigationStack(path: $router[.patients]) {
                PatientScreen()
                    .navigationDestination(for: Route.self) { route in
                        route.destination
                    }
            }
            .tabItem {
                Label("Patient", systemImage: "heart")
            }
        }
    }
}

#Preview {
    ContentView()
        .environment(Router())
}
