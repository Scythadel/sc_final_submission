program planets
  use constants
  use gravity
  use verlet_velocity
  use input
  use output
  implicit none
  character(len=256) :: input_file, output_file
  character(len=name_len), allocatable :: names(:)
  real(dp), allocatable :: mass(:), pos(:,:), vel(:,:), acc(:,:)
  real(dp) :: dt, energy_start, energy_end
  integer :: nbodies, nsteps, step, frames, out_unit

  input_file = 'input.txt'
  output_file = 'output.txt'
  