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
  integer :: nbodies, nsteps, step, frames, out_unit, k_save, m

  input_file = 'input.txt'
  output_file = 'output.txt'
  if (command_argument_count() >= 1) call get_command_argument(1, input_file)
  if (command_argument_count() >= 2) call get_command_argument(2, output_file)

  call read_input(input_file, nbodies, names, mass, pos, vel, dt, nsteps, k_save, m)
  allocate (acc(3, nbodies))
  call acceleration(mass, pos, acc)
  call total_energy(mass, pos, vel, energy_start)
  call header_output(output_file, names, out_unit)
  call append_output(out_unit, 0.0_dp, pos)
  frames = 1
  call print(names, pos, 0, 0.0_dp, frames)

  do step = 1, nsteps
    call verlet(mass, pos, vel, acc, dt)
    if (mod(step, k_save) == 0 .or. step == nsteps) then
      call append_output(out_unit, step * dt, pos)
      frames = frames + 1
    end if
    if (mod(step, m) == 0 .or. step == nsteps) then
      call print(names, pos, step, step * dt, frames)
    end if
  end do
  close (out_unit)

  call total_energy(mass, pos, vel, energy_end)
  print '(a,es10.2)', 'relative energy change: ', (energy_end - energy_start) / abs(energy_start)
end program planets