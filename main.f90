program planets
  use constants
  use forces
  use verlet_velocity
  use input_module
  use output
  implicit none
  character(len=256) :: input_file, output_file
  character(len=name_length), allocatable :: names(:)
  real(dp), allocatable :: mass(:), pos(:,:), vel(:,:), acc(:,:)
  real(dp) :: dt, energy_start, energy_end
  integer :: nbodies, nsteps, step, frames, out_unit

  input_file = 'input.txt'
  output_file = 'output.txt'
  if (command_argument_count() >= 1) call get_command_argument(1, input_file)
  if (command_argument_count() >= 2) call get_command_argument(2, output_file)

  call read_input(input_file, nbodies, names, mass, pos, vel, dt, nsteps)
  allocate (acc(3, nbodies))
  call acceleration(mass, pos, acc)
  call total_energy(mass, pos, vel, energy_start)