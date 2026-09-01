-- ============================================================
-- DAILY QUEST — syllabus seed data (subjects, units, chapters)
-- Generated from DAILY_Syllabus_2026.pdf
-- ============================================================

insert into public.subjects (name, order_index) values
  ('Physics', 1), ('Chemistry', 2), ('Biology', 3)
on conflict (name) do nothing;

-- ---------- Physics ----------
do $$
declare
  v_subject_id uuid;
  v_unit_id uuid;
begin
  select id into v_subject_id from public.subjects where name = 'Physics';

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 1: PHYSICS AND MEASUREMENT', 1)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Units of measurements, System of Units, , S I Units, fundamental and d', 'Units of measurements, System of Units, , S I Units, fundamental and derived units, least count, significant figures, Errors in measurements , Dimensions of Physics quantities, dimensional analysis, and its applications.', 1);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 2: KINEMATICS', 2)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'The frame of reference, motion in a straight line, Position- time grap', 'The frame of reference, motion in a straight line, Position- time graph, speed and velocity; Uniform and non-uniform motion, average speed and instantaneous velocity, uniformly accelerated motion, velocity-time, position-time graph, relations for uniformly accelerated motion, Scalars and Vectors, Vector. Addition and subtraction, , scalar and vector products, Unit Vector, Resolution of a Vector. Relative Velocity, Motion in a plane, Projectile Motion, Uniform Circular Motion.', 1);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 3: LAWS OF MOTION', 3)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Force and inertia, Newton’s First law of motion', 'Force and inertia, Newton’s First law of motion; Momentum, Newton’s Second Law of motion, Impulses; Newton’s Third Law of motion. Law of conservation of linear momentum and its applications. Equilibrium of concurrent forces. Static and Kinetic friction, laws of friction, rolling friction. Dynamics of uniform circular motion: centripetal force and its applications: vehicle on a level circular road, vehicle on a banked road.', 1);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 4: WORK, ENERGY, AND POWER', 4)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Work done by a constant force and a variable force', 'Work done by a constant force and a variable force; kinetic and potential energies, work-energy theorem, power. The potential energy of spring conservation of mechanical energy, conservative and non- conservative forces; motion in a vertical circle: Elastic and inelastic collisions in one and two dimensions.', 1);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 5: ROTATIONAL MOTION', 5)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Centre of the mass of a two-particle system, Centre of the mass of a r', 'Centre of the mass of a two-particle system, Centre of the mass of a rigid body; Basic concepts of rotational motion; moment of a force; torque, angular momentum, conservation of angular momentum and its applications; The moment of inertia, the radius of gyration, values of moments of inertia forsimple geometrical objects, parallel and perpendicular axes theorems, and their applications. Equilibrium of rigid bodies, rigid body rotation and equations of rotational motion , comparison of linear and rotational motions.', 1);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 6: GRAVITATION', 6)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'The universal law of gravitation', 'The universal law of gravitation. Acceleration due to gravity and its variation with altitude and depth. Kepler’s law of planetary motion. Gravitational potential energy; gravitational potential. Escape velocity, Motion of a satellite, orbital velocity, time period and energy of satellite.', 1);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 7: PROPERTIES OF SOLIDS AND LIQUIDS', 7)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Elastic behaviour, Stress-strain relationship, Hooke''s Law', 'Elastic behaviour, Stress-strain relationship, Hooke''s Law. Young''s modulus, bulk modulus, modulus of rigidity. Pressure due to a fluid column; Pascal''s law and its applications. Effect of gravity on fluid pressure. Viscosity. Stokes'' law. terminal velocity, streamline, and turbulent flow.critical velocity . Bernoulli''s principle and its applications. Surface energy and surface tension, angle of contact, excess of pressure across a curved surface, application of surface tension - drops, bubbles, and capillary rise. Heat, temperature, thermal expansion; specific heat capacity, calorimetry; change of state, latent heat. Heat transfer- conduction, convection, and radiation.', 1);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 8: THERMODYNAMICS', 8)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Thermal equilibrium, zeroth law of thermodynamics, the concept of temp', 'Thermal equilibrium, zeroth law of thermodynamics, the concept of temperature. Heat, work, and internal energy. The first law of thermodynamics, isothermal and adiabatic processes. The second law of thermodynamics: reversible and irreversible processes.', 1);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 9: KINETIC THEORY OF GASES', 9)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Equation of state of a perfect gas, work done on compressing a gas, Ki', 'Equation of state of a perfect gas, work done on compressing a gas, Kinetic theory of gases - assumptions, the concept of pressure. Kinetic interpretation of temperature: RMS speed of gas molecules: Degrees of freedom. Law of equipartition of energy and applications to specific heat capacities of gases; Mean free path. Avogadro''s number.', 1);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 10: OSCILLATIONS AND WAVES', 10)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Oscillations and periodic motion — time period, frequency, displacemen', 'Oscillations and periodic motion — time period, frequency, displacement as a function of time. Periodic functions. Simple harmonic motion (S.H.M.) and its equation; phase: oscillations of a spring -restoring force and force constant: energy in S.H.M. - Kinetic and potential energies; Simple pendulum - derivation of expression for its time period: Wave motion. Longitudinal and transverse waves, speed of travelling wave. Displacement relation for a progressive wave. Principle of superposition of waves, reflection of waves. Standing waves in strings and organ pipes, fundamental mode and harmonics. Beats.', 1);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 11: ELECTROSTATICS', 11)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Electric charges: Conservation of charge', 'Electric charges: Conservation of charge. Coulomb''s law forces between two point charges, forces between multiple charges: superposition principle and continuous charge distribution. Electric field: Electric field due to a point charge, Electric field lines. Electric dipole, Electric field due to a dipole. Torque on a dipole in a uniform electric field.', 1);
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Electric flux', 'Electric flux. Gauss''s law and its applications to find field due to infinitely long uniformly charged straight wire, uniformly charged infinite plane sheet, and uniformly charged thin spherical shell. Electric potential and its calculation for a point charge, electric dipole and system of charges; potential difference, Equipotential surfaces, Electrical potential energy of a system of two point charges and of electric dipole in an electrostatic field. Conductors and insulators. Dielectrics and electric polarization, capacitors and capacitances,, the combination of capacitors in series and parallel, capacitance of a parallel plate capacitor with and without dielectric medium between the plates. Energy stored in a capacitor.', 2);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 12: CURRENT ELECTRICITY', 12)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Electric current', 'Electric current. Drift velocity, mobility and their relation with electric current.. Ohm''s law. Electrical resistance.. V-1 characteristics of Ohmic and non-ohmic conductors. Electrical energy and power. Electrical resistivity and conductivity. Series and parallel combinations of resistors; Temperature dependence of resistance. Internal resistance, potential difference and emf of a cell, a combination of cells in series and parallel. Kirchhoff’s laws and their applications. Wheatstone bridge. Metre Bridge.', 1);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 13: MAGNETIC EFFECTS OF CURRENT AND MAGNETISM', 13)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Biot - Savart law and its application to current carrying circular loo', 'Biot - Savart law and its application to current carrying circular loop. Ampere''s law and its applications to infinitely long current carrying straight wire and solenoid. Force on a moving charge in uniform magnetic and electric fields. Force on a current-carrying conductor in a uniform magnetic field. The force between two parallel currents carrying conductors-definition of ampere. Torque experienced by a current loop in a uniform magnetic field: Moving coil galvanometer, its sensitivity, and conversion to ammeter and voltmeter. Current loop as a magnetic dipole and its magnetic dipole moment. Bar magnet as an equivalent solenoid, magnetic field lines; Magnetic field due to a magnetic dipole (bar magnet) along its axis and perpendicular to its axis. Torque on a magnetic dipole in a uniform magnetic field. Para- , dia- and ferromagnetic substances with examples, effect of temperature on magnetic properties.', 1);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 14: ELECTROMAGNETIC INDUCTION AND ALTERNATING CURRENTS', 14)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Electromagnetic induction: Faraday''s law', 'Electromagnetic induction: Faraday''s law. Induced emf and current: Lenz’s Law, Eddy currents. Self and mutual inductance. Alternating currents, peak and RMS value of alternating current/ voltage: reactance and impedance: LCR series circuit, resonance: power in AC circuits, wattless current. AC generator and transformer.', 1);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 15: ELECTROMAGNETIC WAVES', 15)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Displacement current', 'Displacement current. Electromagnetic waves and their characteristics, Transverse nature of electromagnetic waves, Electromagnetic spectrum (radio waves, microwaves, infrared, visible, ultraviolet. X-rays. Gamma rays), Applications of e.m. waves.', 1);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 16: OPTICS', 16)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Reflection of light, spherical mirrors, morror formula', 'Reflection of light, spherical mirrors, morror formula. Refraction of light at plane and spherical surfaces, thin lens formula and lens maker formula. Total internal reflection and its applications. . Magnification. Power of a Lens. Combination of thin lenses in contact. Refraction of light through a prism. Microscope and Astronomical Telescope (reflecting and refracting ) and their magnifying powers. Wave optics: wavefront and Huygens'' principle. Laws of reflection and refraction using Huygens principle. Interference, Young''s double-slit experiment and expression for fringe width, coherent sources, and sustained interference of light. Diffraction due to a single slit, width of central maximum.. Polarization, plane-polarized light: Brewster''s law, uses of plane-polarized light and Polaroid.', 1);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 17: DUAL NATURE OF MATTER AND RADIATION', 17)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Dual nature of radiation', 'Dual nature of radiation. Photoelectric effect. Hertz and Lenard''s observations; Einstein''s photoelectric equation: particle nature of light. Matter waves-wave nature of particle, de Broglie relation..', 1);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 18: ATOMS AND NUCLEI', 18)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Alpha-particle scattering experiment', 'Alpha-particle scattering experiment; Rutherford''s model of atom; Bohr model, energy levels, hydrogen spectrum. Composition and size of nucleus, atomic masses, Mass-energy relation, mass defect; binding energy per nucleon and its variation with mass number, nuclear fission, and fusion.', 1);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 19: ELECTRONIC DEVICES', 19)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Semiconductors', 'Semiconductors; semiconductor diode: I-V characteristics in forward and reverse bias; diode as a rectifier; I-V characteristics of LED. the photodiode, solar cell, and Zener diode; Zener diode as a voltage regulator.. Logic gates (OR. AND. NOT. NAND and NOR).', 1);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 20: EXPERIMENTAL SKILLS', 20)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Familiarity with the basic approach and observations of the experiment', 'Familiarity with the basic approach and observations of the experiments and activities: 1. Vernier calipers-its use to measure the internal and external diameter and depth of a vessel. 2. Screw gauge-its use to determine thickness/ diameter of thin sheet/wire. 3. Simple Pendulum-dissipation of energy by plotting a graph between the square of amplitude and time. 4. Metre Scale - the mass of a given object by the principle of moments. 5. Young''s modulus of elasticity of the material of a metallic wire. 6. Surface tension of water by capillary rise and effect of detergents, 7. Co-efficient of Viscosity of a given viscous liquid by measuring terminal velocity of a given spherical body, 8. Speed of sound in air at room temperature using a resonance tube, 9. Specific heat capacity of a given (1) solid and (ii) liquid by method of mixtures. 10. The resistivity of the material of a given wire using a metre bridge. 11. The resistance of a given wire using Ohm''s law. 12. Resistance and figure of merit of a galvanometer by half deflection method. 13. The focal length of; (i) Convex mirror (ii) Concave mirror, and (ii) Convex lens, using the parallax method. 14. The plot of the angle of deviation vs angle of incidence for a triangular prism. 15. Refractive index of a glass slab using a travelling microscope. 16. Characteristic curves of a p-n junction diode in forward and reverse bias. 17. Characteristic curves of a Zener diode and finding reverse break down voltage. 18. Identification of Diode. LED,. Resistor. A capacitor from a mixed collection of such items.', 1);

end $$;

-- ---------- Chemistry ----------
do $$
declare
  v_subject_id uuid;
  v_unit_id uuid;
begin
  select id into v_subject_id from public.subjects where name = 'Chemistry';

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 1: SOME BASIC CONCEPTS IN CHEMISTRY', 1)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Matter and its nature, Dalton''s atomic theory: Concept of atom, molecu', 'Matter and its nature, Dalton''s atomic theory: Concept of atom, molecule, element, and compound:: Laws of chemical combination; Atomic and molecular masses, mole concept, molar mass, percentage composition, empirical and molecular formulae: Chemical equations and stoichiometry.', 1);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 2: ATOMIC STRUCTURE', 2)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Nature of electromagnetic radiation, photoelectric effect', 'Nature of electromagnetic radiation, photoelectric effect; Spectrum of the hydrogen atom. Bohr model of a hydrogen atom - its postulates, derivation of the relations for the energy of the electron and radii of the different orbits, limitations of Bohr''s model; Dual nature of matter, de Broglie''s relationship. Heisenberg uncertainty principle. Elementary ideas of quantum mechanics, quantum mechanics, the quantum mechanical model of the atom, its important features. Concept of atomic orbitals as one-electron wave functions: Variation of Y and ‘? with r for 1s and 2s orbitals; various quantum numbers (principal, angular momentum, and magnetic quantum numbers) and their significance; shapes of s, p, and d - orbitals, electron spin and spin quantum number: Rules for filling electrons in orbitals — Aufbau principle. Pauli''s exclusion principle and Hund''s rule, electronic configuration of elements, extra stability of half-filled and completely filled orbitals.', 1);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 3: CHEMICAL BONDING AND MOLECULAR STRUCTURE', 3)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Kossel - Lewis approach to chemical bond formation, the concept of ion', 'Kossel - Lewis approach to chemical bond formation, the concept of ionic and covalent bonds. Tonic Bonding: Formation of ionic bonds, factors affecting the formation of ionic bonds; calculation of lattice enthalpy. Covalent Bonding: Concept of electronegativity. Fajan’s rule, dipole moment: Valence Shell Electron Pair Repulsion (VSEPR ) theory and shapes of simple molecules. Quantum mechanical approach to covalent bonding: Valence bond theory - its important features, the concept of hybridization involving s, p, and d orbitals; Resonance. Molecular Orbital Theory - Its important features. LCAOs, types of molecular orbitals (bonding, antibonding), sigma and pi-bonds, molecular orbital electronic configurations of homonuclear diatomic molecules, the concept of bond order, bond length, and bond energy. Elementary idea of metallic bonding. Hydrogen bonding and its applications.', 1);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 4: CHEMICAL THERMODYNAMICS', 4)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Fundamentals of thermodynamics: System and surroundings, extensive and', 'Fundamentals of thermodynamics: System and surroundings, extensive and intensive properties, state functions, types of processes. The first law of thermodynamics - Concept of work, heat internal energy and enthalpy, heat capacity, molar heat capacity; Hess’s law of constant heat summation; Enthalpies of bond', 1);
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'dissociation, combustion, formation, atomization, sublimation, phase t', 'dissociation, combustion, formation, atomization, sublimation, phase transition, hydration, ionization, and solution. The second law of thermodynamics - Spontaneity of processes; AS of the universe and AG of the system as criteria for spontaneity. AG° (Standard Gibbs energy change) and equilibrium constant.', 2);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 5: SOLUTIONS', 5)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Different methods for expressing the concentration of solution - molal', 'Different methods for expressing the concentration of solution - molality, molarity, mole fraction, percentage (by volume and mass both), the vapour pressure of solutions and Raoult''s Law - Ideal and non-ideal solutions, vapour pressure - composition, plots for ideal and non-ideal solutions; Colligative properties of dilute solutions - a relative lowering of vapour pressure, depression of freezing point, the elevation of boiling point and osmotic pressure; Determination of molecular mass using colligative properties; Abnormal value of molar mass, van’t Hoff factor and its significance.', 1);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 6: EQUILIBRIUM', 6)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Meaning of equilibrium, the concept of dynamic equilibrium', 'Meaning of equilibrium, the concept of dynamic equilibrium. Equilibria involving physical processes: Solid-liquid, liquid - gas and solid-gas equilibria, Henry''s law. General characteristics of equilibrium involving physical processes. Equilibrium involving chemical processes: Law of chemical equilibrium, equilibrium constants (Kp and K.) and their significance, the significance of AG and AG® in chemical equilibrium, factors affecting equilibrium concentration, pressure, temperature, the effect of catalyst; Le Chatelier’s principle. Ionic equilibrium: Weak and strong electrolytes, ionization of electrolytes, various concepts of acids and bases (Arrhenius. Bronsted - Lowry and Lewis) and their ionization, acid-base equilibria (including multistage ionization) and ionization constants, ionization of water. pH scale, common ion effect, hydrolysis of salts and pH of their solutions, the solubility of sparingly soluble salts and solubility products, buffer solutions.', 1);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 7: REDOX REACTIONS AND ELECTROCHEMISTRY', 7)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Electronic concepts of oxidation and reduction, redox reactions, oxida', 'Electronic concepts of oxidation and reduction, redox reactions, oxidation number, rules for assigning oxidation number, balancing of redox reactions. Electrolytic and metallic conduction, conductance in electrolytic solutions, molar conductivities and their variation with concentration: Kohlrausch’s law and its applications. Electrochemical cells - Electrolytic and Galvanic cells, different types of electrodes, electrode potentials including standard electrode potential, half - cell and cell reactions, emf of a Galvanic cell and its measurement: Nernst equation and its applications; Relationship between cell potential and Gibbs! energy change: Dry cell and lead accumulator; Fuel cells.', 1);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 8: CHEMICAL KINETICS', 8)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Rate of a chemical reaction, factors affecting the rate of reactions', 'Rate of a chemical reaction, factors affecting the rate of reactions: concentration, temperature, pressure, and catalyst; elementary and complex reactions, order and molecularity of reactions, rate law, rate constant and its units, differential and integral forms of zero and first-order reactions, their characteristics and half-lives, the effect of temperature on the rate of reactions, Arrhenius theory, activation energy and its calculation, collision theory of bimolecular gaseous reactions (no derivation). INORGANIC CHEMISTRY', 1);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 9: CLASSIFICATION OF ELEMENTS AND PERIODICITY IN PROPERTIES', 9)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Modem periodic law and present form of the periodic table, s, p', 'Modem periodic law and present form of the periodic table, s, p. d and f block elements, periodic trends in properties of elements atomic and ionic radii, ionization enthalpy, electron gain enthalpy, valence, oxidation states, and chemical reactivity.', 1);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 10: P- BLOCK ELEMENTS', 10)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Group -13 to Group 18 Elements General Introduction: Electronic config', 'Group -13 to Group 18 Elements General Introduction: Electronic configuration and general trends in physical and chemical properties of elements across the periods and down the groups; unique behaviour of the first element in each group.', 1);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 11: d - and f- BLOCK ELEMENTS', 11)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Transition Elements General introduction, electronic configuration, oc', 'Transition Elements General introduction, electronic configuration, occurrence and characteristics, general trends in properties of the first-row transition elements - physical properties, ionization enthalpy, oxidation states, atomic radii, colour, catalytic behaviour, magnetic properties, complex formation, interstitial compounds, alloy formation; Preparation, properties, and uses of K2Cr2O7, and KMnOs.. Inner Transition Elements Lanthanoids - Electronic configuration, oxidation states, and lanthanoid contraction. Actinoids - Electronic configuration and oxidation states.', 1);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 12: CO-ORDINATION COMPOUNDS', 12)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Introduction to coordination compounds', 'Introduction to coordination compounds. Werner''s theory; ligands, coordination number, denticity. chelation; IUPAC nomenclature of mononuclear co-ordination compounds, isomerism; Bonding-Valence bond approach and basic ideas of Crystal field theory, colour and magnetic properties; Importance of co-ordination compounds (in qualitative analysis, extraction of metals and in biological systems).', 1);
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'ORGANIC CHEMISTRY', 'ORGANIC CHEMISTRY', 2);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 13: PURIFICATION AND CHARACTERISATION OF ORGANIC COMPOUNDS', 13)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Purification - Crystallization, sublimation, distillation, differentia', 'Purification - Crystallization, sublimation, distillation, differential extraction, and chromatography - principles and their applications. Qualitative analysis - Detection of nitrogen, sulphur, phosphorus, and halogens.', 1);
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Quantitative analysis (basic principles only) - Estimation of carbon', 'Quantitative analysis (basic principles only) - Estimation of carbon, hydrogen, nitrogen, halogens, sulphur, phosphorus. Calculations of empirical formulae and molecular formulae: Numerical problems in organic quantitative analysis,', 2);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 14: SOME BASIC PRINCIPLES OF ORGANIC CHEMISTRY', 14)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Tetravalency of carbon: Shapes of simple molecules - hybridization (s', 'Tetravalency of carbon: Shapes of simple molecules - hybridization (s and p): Classification of organic compounds based on functional groups: and those containing halogens, oxygen, nitrogen, and sulphur; Homologous series: Isomerism - structural and stereoisomerism. Nomenclature (Trivial and TUPAC) Covalent bond fission - Homolytic and heterolytic: free radicals, carbocations, and carbanions; stability of carbocations and free radicals, electrophiles, and nucleophiles. Electronic displacement in a covalent bond - Inductive effect, electromeric effect, resonance, and hyperconjugation. Common types of organic reactions- Substitution, addition, elimination, and rearrangement.', 1);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 15: HYDROCARBONS', 15)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Classification, isomerism, IUPAC nomenclature, general methods of prep', 'Classification, isomerism, IUPAC nomenclature, general methods of preparation, properties, and reactions. Alkanes - Conformations: Sawhorse and Newman projections (of ethane): Mechanism of halogenation of alkanes. Alkenes - Geometrical isomerism: Mechanism of electrophilic addition: addition of hydrogen, halogens, water, hydrogen halides (Markownikoffs and peroxide effect): Ozonolysis and polymerization. Alkynes - Acidic character: Addition of hydrogen, halogens, water, and hydrogen halides: Polymerization. Aromatic hydrocarbons - Nomenclature, benzene - structure and aromaticity: Mechanism of electrophilic substitution: halogenation, nitration. Friedel - Craft''s alkylation and acylation, directive influence of the functional group in mono- substituted benzene.', 1);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 16: ORGANIC COMPOUNDS CONTAINING HALOGENS', 16)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'General methods of preparation, properties, and reactions', 'General methods of preparation, properties, and reactions; Nature of C-X bond; Mechanisms of substitution reactions. Uses; Environmental effects of chloroform, iodoform freons, and DDT.', 1);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 17: ORGANIC COMPOUNDS CONTAINING OXYGEN', 17)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'General methods of preparation, properties, reactions, and uses', 'General methods of preparation, properties, reactions, and uses. ALCOHOLS, PHENOLS, AND ETHERS', 1);
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Alcohols: Identification of primary, secondary, and tertiary alcohols', 'Alcohols: Identification of primary, secondary, and tertiary alcohols: mechanism of dehydration. Phenols: Acidic nature, electrophilic substitution reactions: halogenation. nitration and sulphonation. Reimer - Tiemann reaction. Ethers: Structure. Aldehyde and Ketones: Nature of carbonyl group; Nucleophilic addition to >C=O group, relative reactivities of aldehydes and ketones; Important reactions such as - Nucleophilic addition reactions (addition of HCN. NHs, and its derivatives), Grignard reagent; oxidation: reduction (Wolf Kishner and Clemmensen); the acidity of a-hydrogen. aldol condensation, Cannizzaro reaction. Haloform reaction, Chemical tests to distinguish between aldehydes and Ketones. Carboxylic Acids Acidic strength and factors affecting it,', 2);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 18: ORGANIC COMPOUNDS CONTAINING NITROGEN', 18)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'General methods of preparation', 'General methods of preparation. Properties, reactions, and uses. Amines: Nomenclature, classification structure, basic character, and identification of primary, secondary, and tertiary amines and their basic character. Diazonium Salts: Importance in synthetic organic chemistry.', 1);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 19: BIOMOLECULES', 19)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'General introduction and importance of biomolecules', 'General introduction and importance of biomolecules. CARBOHYDRATES - Classification; aldoses and ketoses: monosaccharides (glucose and fructose) and constituent monosaccharides of oligosaccharides (sucrose, lactose, and maltose). PROTEINS - Elementary Idea of a-amino acids, peptide bond, polypeptides. Proteins: primary, secondary, tertiary, and quaternary structure (qualitative idea only), denaturation of proteins, enzymes. VITAMINS - Classification and functions. NUCLEIC ACIDS — Chemical constitution of DNA and RNA. Biological functions of nucleic acids. Hormones (General introduction)', 1);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 20: PRINCIPLES RELATED TO PRACTICAL CHEMISTRY', 20)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Detection of extra elements (Nitrogen, Sulphur, halogens) in organic c', 'Detection of extra elements (Nitrogen, Sulphur, halogens) in organic compounds; Detection of the following functional groups; hydroxyl (alcoholic and phenolic), carbonyl (aldehyde and ketones) carboxyl, and amino groups in organic compounds.', 1);
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'e The chemistry involved in the preparation of the following', 'e The chemistry involved in the preparation of the following:', 2);
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Inorganic compounds', 'Inorganic compounds; Mohr’s salt, potash alum. Organic compounds: Acetanilide, p-nitro acetanilide, aniline yellow, iodoform.', 3);
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'e The chemistry involved in the titrimetric exercises — Acids, bases a', 'e The chemistry involved in the titrimetric exercises — Acids, bases and the use of indicators, oxalic- acid vs KMnOa, Mohr’s salt vs KMnO4', 4);
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'e Chemical principles involved in the qualitative salt analysis: Catio', 'e Chemical principles involved in the qualitative salt analysis: Cations — Pb? Cu» Al", Fe*", Zn?", Ni**, Ca**, Ba**, Mg”", NH} Anions- CO2-, S**,S02-, N°, NO”, Cl, Br, I (Insoluble salts excluded).', 5);
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, '3 4', '3 4', 6);
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Chemical principles involved in the following experiments: 1', 'Chemical principles involved in the following experiments: 1. Enthalpy of solution of CuSO4 2. Enthalpy of neutralization of strong acid and strong base. 3. Preparation of lyophilic and lyophobic sols. 4. Kinetic study of the reaction of iodide ions with hydrogen peroxide at room temperature.', 7);

end $$;

-- ---------- Biology ----------
do $$
declare
  v_subject_id uuid;
  v_unit_id uuid;
begin
  select id into v_subject_id from public.subjects where name = 'Biology';

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 1: Diversity in Living World', 1)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'What is living?', 'What is living? ; Biodiversity; Need for classification;; Taxonomy & Systematics; Concept of species and taxonomical hierarchy; Binomial nomenclature;', 1);
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Five kingdom classification', 'Five kingdom classification; salient features and classification of Monera; Protista and Fungi into major groups; Lichens; Viruses and Viroids.', 2);
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Salient features and classification of plants into major groups-Algae', 'Salient features and classification of plants into major groups-Algae, Bryophytes, Pteridophytes, Gymnosperms (three to five salient and distinguishing features and at least two examples of each category);', 3);
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, '— Salient features and classification of animals-nonchordate up to phy', '— Salient features and classification of animals-nonchordate up to phyla level and chordate up to classes level (three to five salient features and at least two examples).', 4);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 2: Structural Organisation in Animals and Plants', 2)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Morphology and modifications', 'Morphology and modifications; Tissues; Anatomy and functions of different parts of flowering plants: Root, stem, leaf, inflorescence- cymose and recemose, flower, fruit and seed (To be dealt along with the relevant practical of the Practical Syllabus) Family (malvaceae, Cruciferae, leguminoceae, compositae, graminae).', 1);
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Animal tissues', 'Animal tissues; Morphology, anatomy and functions of different systems (digestive, circulatory, respiratory, nervous and reproductive) of an insect (Frog). (Brief account only)', 2);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 3: Cell Structure and Function', 3)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Cell theory and cell as the basic unit of life', 'Cell theory and cell as the basic unit of life; Structure of prokaryotic and eukaryotic cell; Plant cell and animal cell; Cell envelope, cell membrane, cell wall; Cell organelles- structure and function; Endomembrane system-endoplasmic reticulum, Golgi bodies, lysosomes, vacuoles; mitochondria, ribosomes, plastids, micro bodies; Cytoskeleton, cilia, flagella, centrioles (ultra structure and function); Nucleus-nuclear membrane, chromatin, nucleolus.', 1);
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Chemical constituents of living cells: Biomolecules-structure and func', 'Chemical constituents of living cells: Biomolecules-structure and function of proteins, carbodydrates, lipids, nucleic acids; Enzymes-types, properties, enzyme action, classification and nomenclature of anzymes', 2);
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'B Cell division: Cell cycle, mitosis, meiosis and their significance.', 'B Cell division: Cell cycle, mitosis, meiosis and their significance.', 3);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 4: Plant Physiology', 4)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Photosynthesis: Photosynthesis as a means of Autotrophic nutrition', 'Photosynthesis: Photosynthesis as a means of Autotrophic nutrition; Site of photosynthesis take place; pigments involved in Photosynthesis (Elementary idea); Photochemical and biosynthetic phases of photosynthesis; Cyclic and non cyclic and photophosphorylation; Chemiosmotic hypothesis; Photorespiration C3 and C4 pathways; Factors affecting photosynthesis.', 1);
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Respiration: Exchange gases', 'Respiration: Exchange gases; Cellular respiration-glycolysis, fermentation (anaerobic), TCA cycle and electron transport system (aerobic); Energy relations- Number of ATP molecules generated; Amphibolic pathways; Respiratory quotient. + Plant growth and development: Seed germination; Phases of Plant growth and plant growth rate; Conditions of growth; Differentiation, dedifferentiation and redifferentiation; Sequence of developmental process in a plant cell; Growth regulators- auxin, gibberellin, cytokinin, ethylene, ABA;', 2);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 5: Human Physiology', 5)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Breathing and Respiration: Respiratory organs in animals (recall only)', 'Breathing and Respiration: Respiratory organs in animals (recall only); Respiratory system in humans; Mechanism of breathing and its regulation in humans-Exchange of gases, transport of gases and regulation of respiration Respiratory volumes; Disorders related to respiration-Asthma, Emphysema, Occupational respiratory disorders.', 1);
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Body fluids and circulation: Composition of blood, blood groups, coagu', 'Body fluids and circulation: Composition of blood, blood groups, coagulation of blood; Composition of lymph and its function; Human circulatory system-Structure of human heart and blood vessels; Cardiac cycle, cardiac output, ECG, Double circulation; Regulation of cardiac activity; Disorders of circulatory system-Hypertension, Coronary artery disease, Angina pectoris, Heart failure.', 2);
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Excretory products and their elimination: Modes of excretion- Ammonote', 'Excretory products and their elimination: Modes of excretion- Ammonotelism, ureotelism, uricotelism; Human excretory system-structure and fuction; Urine formation, Osmoregulation; Regulation of kidney function-Renin-angiotensin, Atrial Natriuretic Factor, ADH and Diabetes insipidus; Role of other organs in excretion; Disorders; Uraemia, Renal failure, Renal calculi, Nephritis; Dialysis and artificial kidney.', 3);
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Locomotion and Movement: Types of movement- ciliary, fiagellar, muscul', 'Locomotion and Movement: Types of movement- ciliary, fiagellar, muscular; Skeletal muscle- contractile proteins and muscle contraction; Skeletal system and its functions (To be dealt with the relevant practical of Practical syllabus); Joints; Disorders of muscular and skeletal system-Myasthenia gravis, Tetany, Muscular dystrophy, Arthritis, Osteoporosis, Gout.', 4);
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Neural control and coordination: Neuron and nerves', 'Neural control and coordination: Neuron and nerves; Nervous system in humanscentral nervous system, peripheral nervous system and visceral nervous system; Generation and conduction of nerve impulse;', 5);
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Chemical coordination and regulation: Endocrine glands and hormones', 'Chemical coordination and regulation: Endocrine glands and hormones; Human endocrine system-Hypothalamus, Pituitary, Pineal, Thyroid, Parathyroid, Adrenal, Pancreas, Gonads; Mechanism of hormone action (Elementary Idea); Role of hormones as messengers and regulators, Hypo-and hyperactivity and related disorders (Common disorders e.g. Dwarfism, Acromegaly, Cretinism, goiter, exopthalmic goiter, diabetes, Addison’s disease). (Imp: Diseases and disorders mentioned above to be dealt in brief.)', 6);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 6: Reproduction', 6)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Sexual reproduction in flowering plants: Flower structure', 'Sexual reproduction in flowering plants: Flower structure; Development of male and female gametophytes; Pollination-types, agencies and examples; Outbreeding devices; Pollen-Pistil interaction; Double fertilization; Post fertilization events- Development of endosperm and embryo, Development of seed and formation of fruit; Special modes- apomixis, parthenocarpy, polyembryony; Significance of seed and fruit formation.', 1);
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Human Reproduction: Male and female reproductive systems', 'Human Reproduction: Male and female reproductive systems; Microscopic anatomy of testis and ovary; Gametogenesis-spermatogenesis & oogenesis; Menstrual cycle; Fertilisation, embryo development upto blastocyst formation, implantation; Pregnancy and placenta formation (Elementary idea); Parturition (Elementary idea); Lactation (Elementary idea).', 2);
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Reproductive health: Need for reproductive health and prevention of se', 'Reproductive health: Need for reproductive health and prevention of sexually transmitted diseases (STD); Birth control-Need and Methods, Contraception and Medical Termination of Pregnancy (MTP); Amniocentesis; Infertility and assisted reproductive technologies — IVF, ZIFT, GIFT (Elementary idea for general awareness).', 3);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 7: Genetics and Evolution', 7)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Heredity and variation: Mendelian Inheritance', 'Heredity and variation: Mendelian Inheritance; Deviations from Mendelism- Incomplete dominance, Co-dominance, Multiple alleles and Inheritance of blood groups, Pleiotropy; Elementary idea of polygenic inheritance; Chromosome theory of inheritance; Chromosomes and genes; Sex determination-In humans, birds, honey bee; Linkage and crossing over; Sex linked inheritance-Haemophilia, Colour blindness; Mendelian disorders in humans-Thalassemia; Chromosomal disorders in humans; Down’s syndrome, Turner’s and Klinefelter’s syndromes.', 1);
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Molecular basis of Inheritance: Search for genetic material and DNA as', 'Molecular basis of Inheritance: Search for genetic material and DNA as genetic material; Structure of DNA and RNA; DNA packaging; DNA replication; Central dogma; Transcription, genetic code, translation; Gene expression and regulation- Lac Operon; Genome and human genome project; DNA finger printing, protein biosynthesis.', 2);
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Evolution: Origin of life', 'Evolution: Origin of life; Biological evolution and evidences for biological evolution from Paleontology, comparative anatomy, embryology and molecular evidence); Darwin’s contribution, Modern Synthetic theory of Evolution; Mechanism of evolution- Variation (Mutation and Recombination) and Natural Selection with examples, types of natural selection; Gene flow and genetic drift; Hardy-Weinberg’s principle; Adaptive Radiation; Human evolution.', 3);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 8: Biology and Human Welfare', 8)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Health and Disease', 'Health and Disease; Pathogens; parasites causing human diseases (Malaria, Filariasis, Ascariasis. Typhoid, Pneumonia, common cold, amoebiasis, ring worm, dengue, chikungunya); Basic concepts of immunology-vaccines; Cancer, HIV and AIDS; Adolescence, drug and alcohol abuse. Tobacco abuse', 1);
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Microbes in human welfare: In household food processing, industrial pr', 'Microbes in human welfare: In household food processing, industrial production, sewage treatment, energy generation and as biocontrol agents and biofertilizers.', 2);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 9: Biotechnology and Its Applications', 9)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Principles and process of Biotechnology: Genetic engineering (Recombin', 'Principles and process of Biotechnology: Genetic engineering (Recombinant DNA technology). + Application of Biotechnology in health and agriculture: Human insulin and vaccine production, gene therapy; Genetically modified organisms-Bt crops; Transgenic Animals; Biosafety issues-Biopiracy and patents.', 1);

  insert into public.syllabus_units (subject_id, name, order_index)
  values (v_subject_id, 'Unit 10: Ecology and Environment', 10)
  returning id into v_unit_id;
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Organisms and environmentPopulation interactions-mutualism, competitio', 'Organisms and environmentPopulation interactions-mutualism, competition, predation, parasitism; Population attributes-growth, birth rate and death rate, age distribution.', 1);
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Ecosystem: Patterns, components', 'Ecosystem: Patterns, components; productivity and decomposition; Energy flow; Pyramids of number, biomass, energy', 2);
  insert into public.syllabus_chapters (unit_id, name, detail, order_index) values (v_unit_id, 'Biodiversity and its conservation: Concept of Biodiversity', 'Biodiversity and its conservation: Concept of Biodiversity; Patterns of Biodiversity; Importance of Biodiversity; Loss of Biodiversity; Biodiversity conservation; Hotspots, endangered organisms, extinction, Red Data Book, biosphere reserves, National parks and sanctuaries, Sacred Groves.', 3);

end $$;
