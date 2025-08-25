//
//  ContentView.swift
//  Load Restraint Pro
//
//  Created by Hunter Sarnelli on 8/25/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = LoadViewModel()
    @State private var showingExport = false
    @State private var csvData: String = ""
    
    var body: some View {
        NavigationView {
            VStack {
                TextField("Cargo Weight (lbs)", value: $viewModel.cargoWeight, format: .number)
                    .textFieldStyle(.roundedBorder)
                    .padding()
                
                List {
                    ForEach($viewModel.chains) { $chain in
                        NavigationLink(destination: ChainDetailView(chain: $chain, onDelete: {
                            viewModel.chains.removeAll { $0.id == chain.id }
                        })) {
                            VStack(alignment: .leading) {
                                Text("\(chain.name) (\(chain.direction)): Fwd \(String(format: "%.0f", chain.fwdRestraint)) | Aft \(String(format: "%.0f", chain.aftRestraint)) | Vert \(String(format: "%.0f", chain.vertRestraint)) | Lat \(String(format: "%.0f", chain.latRestraint))")
                                if !chain.warning.isEmpty {
                                    Text(chain.warning).foregroundColor(.red).font(.caption)
                                }
                            }
                        }
                    }
                    .onDelete { indices in viewModel.chains.remove(atOffsets: indices) }
                }
                
                Button("Add Chain") { viewModel.addChain() }
                    .padding()
                
                Text("Totals: Fwd \(viewModel.totalFwd, specifier: "%.0f") | Aft \(viewModel.totalAft, specifier: "%.0f") | Vert \(viewModel.totalVert, specifier: "%.0f") | Lat \(viewModel.totalLat, specifier: "%.0f")")
                    .font(.headline)
                
                Text("Required: Fwd \(viewModel.reqFwd, specifier: "%.0f") | Aft \(viewModel.reqAft, specifier: "%.0f") | Vert Up \(viewModel.reqVertUp, specifier: "%.0f") | Lat \(viewModel.reqLat, specifier: "%.0f")")
                    .font(.subheadline)
                
                Button("Reset") { viewModel.reset() }
                    .padding()
                    .foregroundColor(.red)
            }
            .navigationTitle("Chain Calculator")
        //}
        //.sheet(isPresented: $showingExport) {
            //Text(csvData)
                //.padding()
        }
    }
}

#Preview {
    ContentView()
}
