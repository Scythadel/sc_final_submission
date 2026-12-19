module input_module
  use constants
  implicit none
  integer, parameter :: name_length = 16
contains

    subroutine fail(msg)
        character(len=*), intent(in) :: msg
        print *, 'Error: ', trim(msg)
        stop 1
    end subroutine fail

    subroutine next_line(unit, line, ios)
        integer, intent(in) :: unit
        character(len=*), intent(out) :: line
        integer, intent(out) :: ios
        integer :: hash

        do
        read (unit, '(a)', iostat=ios) line
        if (ios /= 0) return
        hash = index(line, '#')
        if (hash > 0) line = line(:hash-1)
        if (len_trim(line) > 0) return
        end do
    end subroutine next_line

    subroutine read_input(filename, nbodies, names, mass, pos, vel, dt, nsteps, k_save, m)
        character(len=*), intent(in) :: filename
        character(len=name_length), allocatable, intent(out) :: names(:)
        real(dp), allocatable, intent(out) :: mass(:), pos(:,:), vel(:,:)
        real(dp), intent(out) :: dt
        integer, intent(out) :: nbodies, nsteps, k_save, m
        character(len=256) :: line, key, value
        real(dp) :: t_total
        integer:: unit, ios, i, eq

        dt = -1.0_dp
        t_total = -1.0_dp
        nsteps = -1
        nbodies = -1
        k_save = -1
        m = -1

        open (newunit=unit, file=filename, status='old', action='read', iostat=ios)
        if (ios /= 0) call fail('cannot open input file '//trim(filename))

        do
        call next_line(unit, line, ios)
        if (ios /= 0) call fail('nbodies not found in input file')
        eq = index(line, '=')
        if (eq == 0) call fail('expected "key=value" but got: '//trim(line))
        key = adjustl(line(:eq-1))
        value = line(eq+1:)
        select case (trim(key))
        case ('dt')
            read (value, *, iostat=ios) dt
        case ('t_total')
            read (value, *, iostat=ios) t_total
        case ('nsteps')
            read (value, *, iostat=ios) nsteps
        case ('nbodies')
            read (value, *, iostat=ios) nbodies
        case ('k_save')
            read (value, *, iostat=ios) k_save
        case ('m')
            read (value, *, iostat=ios) m
        case default
            call fail('unknown key in input file: '//trim(key))
        end select
        if (ios /= 0) call fail('bad value for '//trim(key))
        if (key == 'nbodies') exit
        end do
        
        if (count([dt > 0, t_total > 0, nsteps > 0]) /= 2) &
        call fail('give exactly two of dt, t_total, nsteps (all positive)')
        if (nsteps < 0) nsteps = nint(t_total / dt)
        if (dt < 0) dt = t_total / nsteps
        if (nsteps < 1) call fail('simulation has no steps')
        if (nbodies < 1) call fail('nbodies must be at least 1')
        if (k_save < 1) call fail('k_save must be given and at least 1')
        if (m < 1) call fail('m_print must be given and at least 1')

        allocate (names(nbodies), mass(nbodies), pos(3,nbodies), vel(3,nbodies), stat=ios)
        if (ios /= 0) call fail('could not allocate memory')
        do i = 1, nbodies
        call next_line(unit, line, ios)
        if (ios /= 0) call fail('fewer objects in file than nbodies')
        read (line, *, iostat=ios) names(i), mass(i), pos(:,i), vel(:,i)
        if (ios /= 0) call fail('bad object line: '//trim(line))
        if (mass(i) <= 0) call fail('mass must be positive: '//trim(names(i)))
        end do
        close (unit)
    end subroutine read_input
end module input_module